import Testing
@testable import LabHubDesign

@Suite("HubPalette")
struct PaletteTests {
    @Test("text on background meets WCAG AA (4.5:1) in light and dark", arguments: [HubPalette.Scheme.light, .dark])
    func textContrast(_ scheme: HubPalette.Scheme) {
        for pair in [(HubPalette.text, HubPalette.background), (HubPalette.text, HubPalette.surface),
                     (HubPalette.secondaryText, HubPalette.background), (HubPalette.secondaryText, HubPalette.surface),
                     (HubPalette.danger, HubPalette.background), (HubPalette.success, HubPalette.background)] {
            #expect(pair.0.rgb(scheme).contrast(with: pair.1.rgb(scheme)) >= 4.5, "\(pair) in \(scheme)")
        }
    }

    @Test("accent as button fill carries white text at 4.5:1", arguments: [HubPalette.Scheme.light, .dark])
    func accentFill(_ scheme: HubPalette.Scheme) {
        #expect(HubPalette.accent.rgb(scheme).contrast(with: HubPalette.onAccent.rgb(scheme)) >= 4.5)
    }

    @Test("light and dark differ for background and text")
    func schemesDiffer() {
        #expect(HubPalette.background.rgb(.light) != HubPalette.background.rgb(.dark))
        #expect(HubPalette.text.rgb(.light) != HubPalette.text.rgb(.dark))
    }

    @Test("contrast of black on white is 21:1")
    func contrastMath() {
        #expect(abs(RGB(0, 0, 0).contrast(with: RGB(1, 1, 1)) - 21) < 0.001)
    }
}
