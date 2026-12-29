import CoreText
import SwiftUI
import Testing
@testable import LabHubDesign

@Suite("HubPalette")
struct PaletteTests {
    @Test("increased contrast preserves the checked token colors", arguments: [HubPalette.Scheme.light, .dark])
    func increasedContrast(_ scheme: HubPalette.Scheme) {
        var standard = EnvironmentValues()
        standard.colorScheme = scheme == .light ? .light : .dark
        var increased = standard
        increased._colorSchemeContrast = .increased
        for token in [HubPalette.background, HubPalette.surface, HubPalette.fieldOutline, HubPalette.text,
                      HubPalette.secondaryText, HubPalette.accent, HubPalette.onAccent, HubPalette.danger, HubPalette.success] {
            let normal = token.resolve(in: standard).resolve(in: standard)
            let high = token.resolve(in: increased).resolve(in: increased)
            #expect(normal == high)
        }
    }
    @Test("tokens carry the lab glass values of the catalogue", arguments: [
        (HubPalette.background, 0xE6ECEC, 0x0B1113), (HubPalette.surface, 0xF9FBFB, 0x141D20),
        (HubPalette.text, 0x14292D, 0xE9F3F3), (HubPalette.secondaryText, 0x4A6066, 0x9FB4B8),
        (HubPalette.accent, 0xF4822F, 0xFF9A4F), (HubPalette.onAccent, 0x241003, 0x241003),
        (HubPalette.accentText, 0xA03F00, 0xFFB07A), (HubPalette.success, 0x0A6A55, 0x5BCFB2),
        (HubPalette.danger, 0xAD0F3F, 0xFF93AB), (HubPalette.glass, 0x7FA9A8, 0x4D7A7C),
    ] as [(HubColorToken, UInt32, UInt32)])
    func labGlassValues(_ token: HubColorToken, _ light: UInt32, _ dark: UInt32) {
        #expect(token.rgb(.light) == RGB(hex: light))
        #expect(token.rgb(.dark) == RGB(hex: dark))
    }

    @Test("text colors meet WCAG AA (4.5:1) on background and plates", arguments: [HubPalette.Scheme.light, .dark])
    func textContrast(_ scheme: HubPalette.Scheme) {
        for foreground in [HubPalette.text, HubPalette.secondaryText, HubPalette.accentText, HubPalette.success, HubPalette.danger] {
            for background in [HubPalette.background, HubPalette.surface] {
                #expect(foreground.rgb(scheme).contrast(with: background.rgb(scheme)) >= 4.5, "\(foreground) in \(scheme)")
            }
        }
    }

    @Test("the empty field is distinguishable from its surroundings", arguments: [HubPalette.Scheme.light, .dark])
    func fieldOutlineContrast(_ scheme: HubPalette.Scheme) {
        let outline = HubPalette.fieldOutline.rgb(scheme)
        #expect(outline.contrast(with: HubPalette.background.rgb(scheme)) >= 3)
        #expect(outline.contrast(with: HubPalette.surface.rgb(scheme)) >= 3)
    }

    @Test("the orange button fill carries its dark label at 4.5:1", arguments: [HubPalette.Scheme.light, .dark])
    func accentFill(_ scheme: HubPalette.Scheme) {
        #expect(HubPalette.accent.rgb(scheme).contrast(with: HubPalette.onAccent.rgb(scheme)) >= 4.5)
    }

    @Test("the selection fill carries white text at 4.5:1 and stands out from the background at 3:1",
          arguments: [HubPalette.Scheme.light, .dark])
    func selectionFill(_ scheme: HubPalette.Scheme) {
        #expect(HubPalette.selection.rgb(scheme).contrast(with: RGB(1, 1, 1)) >= 4.5)
        #expect(HubPalette.selection.rgb(scheme).contrast(with: HubPalette.background.rgb(scheme)) >= 3)
    }

    @Test("contrast of black on white is 21:1")
    func contrastMath() {
        #expect(abs(RGB(0, 0, 0).contrast(with: RGB(1, 1, 1)) - 21) < 0.001)
    }
}

@Suite("HubType and HubMotion")
struct TypeAndMotionTests {
    @Test("the bundled heading font registers and resolves by name")
    func headingFont() {
        #expect(HubType.registerFonts())
        let font = CTFontCreateWithName(HubType.headingFontName as CFString, 20, nil)
        #expect(CTFontCopyPostScriptName(font) as String == HubType.headingFontName)
    }

    @Test("reduce motion removes the animation")
    func reduceMotion() {
        #expect(HubMotion.control(reduceMotion: true) == nil)
        #expect(HubMotion.control(reduceMotion: false) != nil)
    }
}
