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

    public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        let value = rgb(environment.colorScheme == .dark ? .dark : .light)
        return Color(red: value.red, green: value.green, blue: value.blue)
    }
}

/// Shared colors of all Lab Hub module apps. Pairs used for text carry at least 4.5:1 (WCAG AA), see the tests.
public enum HubPalette {
    public enum Scheme: Sendable { case light, dark }

    public static let background = HubColorToken(light: RGB(hex: 0xFAFAFB), dark: RGB(hex: 0x101114))
    public static let surface = HubColorToken(light: RGB(hex: 0xF0F1F4), dark: RGB(hex: 0x1C1D22))
    public static let text = HubColorToken(light: RGB(hex: 0x15161A), dark: RGB(hex: 0xF2F3F5))
    public static let secondaryText = HubColorToken(light: RGB(hex: 0x555A66), dark: RGB(hex: 0xA9ADB8))
    public static let accent = HubColorToken(light: RGB(hex: 0x0A5BD8), dark: RGB(hex: 0x2F66D8))
    public static let onAccent = HubColorToken(light: RGB(hex: 0xFFFFFF), dark: RGB(hex: 0xFFFFFF))
    public static let success = HubColorToken(light: RGB(hex: 0x1B7A3A), dark: RGB(hex: 0x5BD07A))
    public static let danger = HubColorToken(light: RGB(hex: 0xB3261E), dark: RGB(hex: 0xFF8A80))
}
