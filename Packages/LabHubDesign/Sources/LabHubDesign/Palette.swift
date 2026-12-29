import SwiftUI

public struct RGB: Equatable, Sendable {
    public let red: Double, green: Double, blue: Double
    public init(_ red: Double, _ green: Double, _ blue: Double) { (self.red, self.green, self.blue) = (red, green, blue) }
    public init(hex: UInt32) {
        self.init(Double((hex >> 16) & 0xFF) / 255, Double((hex >> 8) & 0xFF) / 255, Double(hex & 0xFF) / 255)
    }

    /// WCAG 2.x relative luminance.
    var luminance: Double {
        func channel(_ value: Double) -> Double { value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
    }

    /// WCAG contrast ratio, 1 ... 21.
    public func contrast(with other: RGB) -> Double {
        let (a, b) = (luminance, other.luminance)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}

/// A color with a light and a dark value; used directly as a `ShapeStyle`, so it follows the system appearance.
public struct HubColorToken: ShapeStyle, Sendable {
    let light: RGB
    let dark: RGB

    public func rgb(_ scheme: HubPalette.Scheme) -> RGB { scheme == .light ? light : dark }

    public func color(_ scheme: HubPalette.Scheme) -> Color {
        let value = rgb(scheme)
        return Color(red: value.red, green: value.green, blue: value.blue)
    }

    public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        color(environment.colorScheme == .dark ? .dark : .light)
    }
}

/// Shared "lab glass" colors of all Lab Hub module apps (catalogue `lab-glass`, section Apple apps).
/// Pairs used for text carry at least 4.5:1 (WCAG AA), see the tests.
public enum HubPalette {
    public enum Scheme: Sendable { case light, dark }

    public static let background = HubColorToken(light: RGB(hex: 0xE6ECEC), dark: RGB(hex: 0x0B1113))
    /// Fields and plates on the background.
    public static let surface = HubColorToken(light: RGB(hex: 0xF9FBFB), dark: RGB(hex: 0x141D20))
    /// Boundary of an empty field against both the field and the page.
    static let fieldOutline = HubColorToken(light: RGB(hex: 0x73868A), dark: RGB(hex: 0x81989C))
    public static let text = HubColorToken(light: RGB(hex: 0x14292D), dark: RGB(hex: 0xE9F3F3))
    public static let secondaryText = HubColorToken(light: RGB(hex: 0x4A6066), dark: RGB(hex: 0x9FB4B8))
    /// Orange fill of the main action. Its label is `onAccent`, never white.
    public static let accent = HubColorToken(light: RGB(hex: 0xF4822F), dark: RGB(hex: 0xFF9A4F))
    public static let onAccent = HubColorToken(light: RGB(hex: 0x241003), dark: RGB(hex: 0x241003))
    /// Orange for text, symbols and the app tint: the fill orange is too faint for that on light backgrounds.
    public static let accentText = HubColorToken(light: RGB(hex: 0xA03F00), dark: RGB(hex: 0xFFB07A))
    /// Fill of a selected sidebar row: the system writes white on it, which the light `accentText` of dark mode cannot carry.
    public static let selection = HubColorToken(light: RGB(hex: 0xA03F00), dark: RGB(hex: 0xC2540A))
    public static let success = HubColorToken(light: RGB(hex: 0x0A6A55), dark: RGB(hex: 0x5BCFB2))
    public static let danger = HubColorToken(light: RGB(hex: 0xAD0F3F), dark: RGB(hex: 0xFF93AB))
    /// Teal of the glassware and the hairline of plates.
    public static let glass = HubColorToken(light: RGB(hex: 0x7FA9A8), dark: RGB(hex: 0x4D7A7C))
}
