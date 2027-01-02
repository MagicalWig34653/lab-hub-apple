import SwiftUI

/// Shared motion values: things glide into place, they do not bounce. `nil` with "Reduce Motion".
public enum HubMotion {
    public static func control(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .timingCurve(0.22, 0.8, 0.26, 1, duration: 0.22)
    }
}

extension View {
    /// The main action of a page: system glass with the orange fill and its dark label.
    public func hubPrimaryButton() -> some View { modifier(HubPrimaryButton()) }

    /// A native text field on a plate with a fine neutral line.
    public func hubField() -> some View { modifier(HubField(editing: nil)) }

    /// The same plate for an editor that manages focus itself.
    public func hubField(editing: Binding<Bool>) -> some View { modifier(HubField(editing: editing)) }
}

private struct HubPrimaryButton: ViewModifier {
    func body(content: Content) -> some View {
        let content = content.fontWeight(.semibold)
        #if os(visionOS)
        content.buttonStyle(.borderedProminent).tint(HubPalette.accent).foregroundStyle(HubPalette.onAccent)
        #elseif os(macOS)
        content.buttonStyle(HubMacPrimaryButton())
        #else
        content.buttonStyle(.glassProminent).tint(HubPalette.accent).foregroundStyle(HubPalette.onAccent).controlSize(.large)
        #endif
    }
}

#if os(macOS)
/// The Mac draws the label of a prominent system button white, whatever foreground style is set; white on the orange
/// fill is about 2:1. So the same system glass with the label color given here.
private struct HubMacPrimaryButton: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(HubPalette.onAccent)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .glassEffect(.regular.tint(HubPalette.accent.color(colorScheme == .dark ? .dark : .light)).interactive(),
                         in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
#endif

private struct HubField: ViewModifier {
    let editing: Binding<Bool>?
    @Environment(\.colorSchemeContrast) private var contrast
    @FocusState private var focused: Bool

    func body(content: Content) -> some View {
        let outline = contrast == .increased ? HubPalette.secondaryText : HubPalette.fieldOutline
        let isEditing = editing?.wrappedValue ?? focused
        return content
            .textFieldStyle(.plain)
            .focused($focused)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .background(HubPalette.surface, in: RoundedRectangle(cornerRadius: 12))
            // The focus ring of the plain style is missing, so the neutral line gets stronger; no colored edge.
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isEditing ? HubPalette.text : outline, lineWidth: isEditing ? 2 : 1)
            }
            // The whole plate is the hit region, not only the line of text.
            .contentShape(Rectangle())
            .onTapGesture {
                if let editing { editing.wrappedValue = true } else { focused = true }
            }
    }
}
