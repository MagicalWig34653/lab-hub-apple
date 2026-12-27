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
    public func hubField() -> some View { modifier(HubField()) }
}

private struct HubPrimaryButton: ViewModifier {
    func body(content: Content) -> some View {
        let content = content.fontWeight(.semibold)
        #if os(visionOS)
        content.buttonStyle(.borderedProminent).tint(HubPalette.accent).foregroundStyle(HubPalette.onAccent)
        #else
        content.buttonStyle(.glassProminent).tint(HubPalette.accent).foregroundStyle(HubPalette.onAccent).controlSize(.large)
        #endif
    }
}

private struct HubField: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast
    @FocusState private var focused: Bool

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .focused($focused)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .background(HubPalette.surface, in: RoundedRectangle(cornerRadius: 12))
            // The focus ring of the plain style is missing, so the neutral line gets stronger; no colored edge.
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(focused ? HubPalette.text : HubPalette.secondaryText, lineWidth: focused ? 2 : 1)
                    .opacity(focused || contrast == .increased ? 1 : 0.6)
            }
            // The whole plate is the hit region, not only the line of text.
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
    }
}
