import LabHubClient
import LabHubDesign
import SwiftUI

/// Empty shell of the "docs" app (APP-M0): checks the entered hub address with the shared `HubAddress` rules.
/// Sign-in, scanner and inbox follow in APP-M1.
struct DocsRootView: View {
    @State private var input = ""
    @State private var result: Result<HubAddress, HubAddress.Failure>?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("docs")
                .font(.largeTitle.bold())
                .foregroundStyle(HubPalette.text)
                .accessibilityIdentifier("title")
            Text("Verbinde die App mit deinem Lab Hub.")
                .foregroundStyle(HubPalette.secondaryText)
            TextField("Adresse des Hubs", text: $input)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                #endif
                .onSubmit(check)
                .accessibilityIdentifier("hub-address")
            Button("Adresse prüfen", action: check)
                .buttonStyle(.borderedProminent)
                .tint(HubPalette.accent)
                .accessibilityIdentifier("check-address")
            switch result {
            case .none:
                EmptyView()
            case .success(let address):
                Label("Adresse ist gültig: \(address.baseURL.absoluteString). Die Anmeldung kommt mit dem nächsten Schritt.", systemImage: "checkmark.circle")
                    .foregroundStyle(HubPalette.success)
                    .accessibilityIdentifier("address-ok")
            case .failure(let failure):
                Label(failure.message, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(HubPalette.danger)
                    .accessibilityIdentifier("address-error")
            }
            Spacer()
        }
        .padding()
        .frame(maxWidth: 520, maxHeight: .infinity, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .background(HubPalette.background)
    }

    private func check() {
        do { result = .success(try HubAddress(input)) } catch let failure as HubAddress.Failure { result = .failure(failure) } catch { result = .failure(.invalid) }
    }
}
