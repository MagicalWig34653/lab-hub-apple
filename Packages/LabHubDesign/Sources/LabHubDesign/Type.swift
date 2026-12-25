import CoreText
import SwiftUI

/// Headings use National Park (SIL OFL, licence next to the font file); everything else stays in the system text styles.
public enum HubType {
    public static let headingFontName = "NationalPark-Bold"

    private static let registered: Bool = {
        guard let url = Bundle.module.url(forResource: headingFontName, withExtension: "ttf", subdirectory: "Resources")
        else { return false }
        return CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }()

    /// Registers the bundled font once per process.
    @discardableResult
    public static func registerFonts() -> Bool { registered }

    /// Page title; grows with the text size the user has chosen.
    public static var pageTitle: Font { heading(size: 34, relativeTo: .largeTitle) }

    public static func heading(size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        registerFonts()
        return .custom(headingFontName, size: size, relativeTo: style)
    }
}
