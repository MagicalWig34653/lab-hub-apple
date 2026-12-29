import LabHubClient
import LabHubDesign
import SwiftUI

/// Empty shell of the "docs" app (APP-M0): checks the entered hub address with the shared `HubAddress` rules.
/// Sign-in, scanner and inbox follow in APP-M1.
struct DocsRootView: View {
    private enum Page: Hashable { case connection }

    /// Adaptive two-column shell (iPad, Mac, iPhone Duo unfolded); on a narrow screen only the detail column shows.
    @State private var column: NavigationSplitViewColumn = .detail
    /// The selection is what lets the sidebar row lead back to the page on a narrow screen.
    @State private var page: Page? = .connection

    @Environment(\.colorScheme) private var scheme

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var narrow: Bool { sizeClass == .compact }
    #else
    private var narrow: Bool { false }
    #endif

    var body: some View {
        NavigationSplitView(preferredCompactColumn: $column) {
            // Inbox and review stack join the list once they are built (APP-M1): no rows that do nothing.
            List(selection: $page) {
                HStack {
                    Label("Verbindung", systemImage: "network")
                    Spacer(minLength: 4)
                    if page == .connection {
                        Image(systemName: "checkmark")
                            .font(.footnote.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                }
                // Beside the page the unfocused row turns gray in dark mode, where the orange glyph only reaches 2.6:1.
                .listItemTint(scheme == .dark && !narrow ? .fixed(HubPalette.text.color(.dark)) : nil)
                .tag(Page.connection)
            }
            .fontWeight(.medium)
            .tint(HubPalette.selection)
            // Full screen on a narrow layout: lab glass like every page. Beside the page it stays system glass.
            .scrollContentBackground(narrow ? .hidden : .automatic)
            .background(narrow ? AnyShapeStyle(HubPalette.background) : AnyShapeStyle(.clear))
            .navigationTitle("docs")
            #if os(iOS)
            // The system title cannot take the heading font, so the narrow overview brings its own large title.
            .toolbar {
                if narrow {
                    ToolbarItem(placement: .largeTitle) {
                        Text("docs")
                            .font(HubType.pageTitle)
                            .foregroundStyle(HubPalette.text)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            #elseif os(macOS)
            .navigationSplitViewColumnWidth(min: 180, ideal: 200)
            #endif
        } detail: {
            ConnectionView()
        }
        #if os(macOS)
        // Smallest size at which the whole page fits beside the sidebar, the longest message included.
        .frame(minWidth: 640, minHeight: 440)
        #endif
        .onChange(of: page) { if page != nil { column = .detail } }
        .onChange(of: column) { if column == .sidebar { page = nil } }
    }
}

private struct ConnectionView: View {
    @State private var input = ""
    @State private var result: Result<HubAddress, HubAddress.Failure>?
    @FocusState private var editing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("docs")
                    .font(HubType.pageTitle)
                    .foregroundStyle(HubPalette.text)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("title")
                Text("Prüfe die Adresse deines Lab Hubs.")
                    .foregroundStyle(HubPalette.secondaryText)
                    .accessibilityIdentifier("intro")
                // Label and example are texts of their own: they stay while typing and wrap at large text sizes,
                // which a placeholder does not.
                VStack(alignment: .leading, spacing: 6) {
                    Text("Adresse des Hubs")
                        .font(.headline)
                        .accessibilityIdentifier("address-label")
                    addressField
                    Text("Beispiel: hub.beispiel.de")
                        .font(.subheadline)
                        .foregroundStyle(HubPalette.secondaryText)
                        .accessibilityIdentifier("address-example")
                }
                Button("Adresse prüfen", action: check)
                    .hubPrimaryButton()
                    .accessibilityIdentifier("check-address")
                status
            }
            .foregroundStyle(HubPalette.text)
            .padding()
            .frame(maxWidth: 520, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(HubPalette.background)
        #if os(iOS)
        .scrollDismissesKeyboard(.interactively)
        #endif
        // A verdict belongs to the address it was given for.
        .onChange(of: input) { old, new in
            // A wrapping field takes the return key as a line break; here it means "check".
            if new.contains("\n") {
                input = new.replacing("\n", with: "")
                check()
            } else if old.replacing("\n", with: "") != new {
                result = nil
            }
        }
        .sensoryFeedback(trigger: result) { _, new in
            switch new {
            case .success: .success
            case .failure: .error
            case .none: nil
            }
        }
    }

    private var addressField: some View {
        // At accessibility text sizes the address wraps instead of ending in "…".
        TextField("", text: $input, axis: typeSize.isAccessibilitySize ? .vertical : .horizontal)
            // No hyphenation inside an address.
            .typesettingLanguage(Locale.Language(identifier: "zxx"))
            .hubField()
            .focused($editing)
            .autocorrectionDisabled()
            #if os(iOS)
            .textInputAutocapitalization(.never)
            .keyboardType(.URL)
            .textContentType(.URL)
            .submitLabel(.go)
            #endif
            .onSubmit(check)
            .accessibilityLabel("Adresse des Hubs")
            .accessibilityIdentifier("hub-address")
    }

    @ViewBuilder private var status: some View {
        switch result {
        case .none:
            EmptyView()
        case .success(let address):
            Label { Text(validMessage(address)) } icon: { Image(systemName: "checkmark.circle").fontWeight(.medium) }
                .foregroundStyle(HubPalette.success)
                .accessibilityIdentifier("address-ok")
        case .failure(let failure):
            Label { Text(failure.message) } icon: { Image(systemName: "exclamationmark.triangle").fontWeight(.medium) }
                .foregroundStyle(HubPalette.danger)
                .accessibilityIdentifier("address-error")
        }
    }

    private func validMessage(_ address: HubAddress) -> AttributedString {
        var url = AttributedString(address.baseURL.absoluteString)
        // No language, no hyphenation: a hyphen inside an address looks like part of it.
        url.languageIdentifier = "zxx"
        return AttributedString("Die Schreibweise stimmt:\n") + url
            + AttributedString("\nNoch nicht verbunden: Die Anmeldung gibt es in dieser Version noch nicht.")
    }

    private func check() {
        // The keyboard would hide the verdict with large text or in landscape.
        editing = false
        let checked: Result<HubAddress, HubAddress.Failure>
        do { checked = .success(try HubAddress(input)) } catch let failure as HubAddress.Failure { checked = .failure(failure) } catch { checked = .failure(.invalid) }
        withAnimation(HubMotion.control(reduceMotion: reduceMotion)) { result = checked }
        // VoiceOver does not notice new text below the button by itself.
        switch checked {
        case .success: AccessibilityNotification.Announcement("Die Schreibweise stimmt. Noch nicht verbunden.").post()
        case .failure(let failure): AccessibilityNotification.Announcement(failure.message).post()
        }
    }
}
