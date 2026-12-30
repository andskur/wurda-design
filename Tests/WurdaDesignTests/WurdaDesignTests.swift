import CoreText
import Foundation
import Testing
@testable import WurdaDesign

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

@Suite("WurdaDesign Tokens and Fonts")
struct WurdaDesignTests {
    private static func parseHex(_ hex: String) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = UInt32(cleaned, radix: 16)!
        return (
            CGFloat((value >> 16) & 0xFF) / 255.0,
            CGFloat((value >> 8) & 0xFF) / 255.0,
            CGFloat(value & 0xFF) / 255.0
        )
    }

    @Test("Every color token resolves light and dark appearances matching token hex")
    func colorAppearancesMatch() throws {
        #expect(WurdaColorTokens.all.count == 23)
        for spec in WurdaColorTokens.all {
            let expectedLight = Self.parseHex(spec.lightHex)
            let expectedDark = Self.parseHex(spec.darkHex)

            #if canImport(AppKit)
            let nsColor = try #require(NSColor(named: spec.assetName, bundle: WurdaColor.bundle))
            var lightResolved: NSColor?
            var darkResolved: NSColor?
            NSAppearance(named: .aqua)?.performAsCurrentDrawingAppearance {
                lightResolved = nsColor.usingColorSpace(.sRGB)
            }
            NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
                darkResolved = nsColor.usingColorSpace(.sRGB)
            }
            let light = try #require(lightResolved)
            let dark = try #require(darkResolved)
            #expect(abs(light.redComponent - expectedLight.r) < 0.004, "\(spec.token) light red mismatch")
            #expect(abs(light.greenComponent - expectedLight.g) < 0.004, "\(spec.token) light green mismatch")
            #expect(abs(light.blueComponent - expectedLight.b) < 0.004, "\(spec.token) light blue mismatch")
            #expect(abs(dark.redComponent - expectedDark.r) < 0.004, "\(spec.token) dark red mismatch")
            #expect(abs(dark.greenComponent - expectedDark.g) < 0.004, "\(spec.token) dark green mismatch")
            #expect(abs(dark.blueComponent - expectedDark.b) < 0.004, "\(spec.token) dark blue mismatch")
            #elseif canImport(UIKit)
            let uiColor = try #require(UIColor(named: spec.assetName, in: WurdaColor.bundle, compatibleWith: nil))
            let light = uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            let dark = uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
            var lr: CGFloat = 0, lg: CGFloat = 0, lb: CGFloat = 0, la: CGFloat = 0
            var dr: CGFloat = 0, dg: CGFloat = 0, db: CGFloat = 0, da: CGFloat = 0
            light.getRed(&lr, green: &lg, blue: &lb, alpha: &la)
            dark.getRed(&dr, green: &dg, blue: &db, alpha: &da)
            #expect(abs(lr - expectedLight.r) < 0.004, "\(spec.token) light red mismatch")
            #expect(abs(lg - expectedLight.g) < 0.004, "\(spec.token) light green mismatch")
            #expect(abs(lb - expectedLight.b) < 0.004, "\(spec.token) light blue mismatch")
            #expect(abs(dr - expectedDark.r) < 0.004, "\(spec.token) dark red mismatch")
            #expect(abs(dg - expectedDark.g) < 0.004, "\(spec.token) dark green mismatch")
            #expect(abs(db - expectedDark.b) < 0.004, "\(spec.token) dark blue mismatch")
            #endif
        }
    }

    @Test("Every bundled font registers with its expected PostScript name")
    func fontsRegisterWithExpectedPostScriptNames() throws {
        #expect(WurdaFonts.registerAll())
        for face in WurdaFonts.allFaces {
            let url = try #require(WurdaFonts.fontURL(for: face), "Missing font resource \(face.fileName).ttf")
            let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor] ?? []
            #expect(!descriptors.isEmpty, "No descriptors for \(face.fileName)")
            let font = CTFontCreateWithName(face.postScriptName as CFString, 16, nil)
            let actualName = CTFontCopyPostScriptName(font) as String
            #expect(actualName == face.postScriptName, "Expected \(face.postScriptName), got \(actualName)")
        }
    }

    private static func missingCodepoints(in font: CTFont, text: String) -> [String] {
        var missing: [String] = []
        for scalar in text.unicodeScalars {
            let utf16 = Array(String(scalar).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: utf16.count)
            let ok = CTFontGetGlyphsForCharacters(font, utf16, &glyphs, utf16.count)
            if !ok || glyphs[0] == 0 {
                missing.append(String(format: "U+%04X", scalar.value))
            }
        }
        return missing
    }

    @Test("Wurda Runes covers all 5 alphabets, dividers, and ZWJ, and falls back to Noto Sans Runic for missing signs")
    func runicGlyphCoverage() {
        WurdaFonts.registerAll()
        let allRunes = "ᚠᚡᚢᚣᚤᚦᚧᚨᚩᚪᚫᚬᚭᚮᚯᚱᚲᚳᚴᚵᚶᚷᚸᚹᚺᚻᚼᚽᚾᚿᛁᛂᛃᛄᛅᛆᛇᛈᛉᛊᛋᛌᛏᛐᛑᛒᛓᛔᛖᛗᛘᛙᛚᛛᛜᛝᛞᛟᛠᛡᛢᛣᛤᛥᛦᛧ᛫᛬᛭ᛯ"
        #expect(allRunes.unicodeScalars.count == 70)
        for face in [WurdaFonts.wurdaRunes, WurdaFonts.wurdaRunesBold] {
            let font = CTFontCreateWithName(face.postScriptName as CFString, 24, nil)
            #expect(Self.missingCodepoints(in: font, text: allRunes + " \u{200D}").isEmpty)
            // Verify U+16A5 (ᚥ) is absent from Wurda Runes itself.
            #expect(Self.missingCodepoints(in: font, text: "\u{16A5}") == ["U+16A5"])
        }

        // Verify CoreText cascade fallback resolves U+16A5 (ᚥ) to NotoSansRunic-Regular.
        let sample = "\u{16A5}" as CFString
        let range = CFRange(location: 0, length: 1)
        let ctFont = WurdaTypography.runicCTFont(size: 24)
        #expect((CTFontCopyPostScriptName(ctFont) as String) == WurdaFonts.wurdaRunes.postScriptName)
        let resolvedCT = CTFontCreateForString(ctFont, sample, range)
        #expect((CTFontCopyPostScriptName(resolvedCT) as String) == WurdaFonts.notoSansRunic.postScriptName)
        #expect(Self.missingCodepoints(in: resolvedCT, text: "\u{16A5}").isEmpty)

        // Verify standard rune stays in WurdaRunes-Regular.
        let runeSample = "ᚠ" as CFString
        let resolvedRune = CTFontCreateForString(ctFont, runeSample, range)
        #expect((CTFontCopyPostScriptName(resolvedRune) as String) == WurdaFonts.wurdaRunes.postScriptName)

        #if canImport(UIKit)
        let uiFont = WurdaTypography.runicUIFont(size: 24)
        let resolvedUI = CTFontCreateForString(uiFont as CTFont, sample, range)
        #expect((CTFontCopyPostScriptName(resolvedUI) as String) == WurdaFonts.notoSansRunic.postScriptName)
        #elseif canImport(AppKit)
        let nsFont = WurdaTypography.runicNSFont(size: 24)
        let resolvedNS = CTFontCreateForString(nsFont as CTFont, sample, range)
        #expect((CTFontCopyPostScriptName(resolvedNS) as String) == WurdaFonts.notoSansRunic.postScriptName)
        #endif

        // Verify Noto Sans Runic fallback directly covers U+16A5 and lore-only runes.
        let noto = CTFontCreateWithName(WurdaFonts.notoSansRunic.postScriptName as CFString, 24, nil)
        #expect(Self.missingCodepoints(in: noto, text: "\u{16A5}ᛨᛮᛰ").isEmpty)
    }

    @Test("Source Serif 4 covers Latin Extended letters and combining marks, and Gothic covers sample text")
    func lemmaAndGothicGlyphCoverage() {
        WurdaFonts.registerAll()
        let serif = CTFontCreateWithName(WurdaFonts.sourceSerifRegular.postScriptName as CFString, 16, nil)
        #expect(Self.missingCodepoints(in: serif, text: WurdaTypography.lemmaDisplayString("ǫǭǫ\u{0302}ąōūþð\u{0302}\u{0328}")).isEmpty)
        let gothic = CTFontCreateWithName(WurdaFonts.notoSansGothic.postScriptName as CFString, 16, nil)
        #expect(Self.missingCodepoints(in: gothic, text: "𐍅𐌿𐌻𐍆𐍃").isEmpty)
    }

    private static func relativeLuminance(_ hex: String) -> Double {
        let rgb = parseHex(hex)
        func linear(_ c: CGFloat) -> Double {
            let d = Double(c)
            return d <= 0.03928 ? d / 12.92 : pow((d + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(rgb.r) + 0.7152 * linear(rgb.g) + 0.0722 * linear(rgb.b)
    }

    private static func contrastRatio(_ hexA: String, _ hexB: String) -> Double {
        let a = relativeLuminance(hexA)
        let b = relativeLuminance(hexB)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    @Test("WurdaAccent.red matches default color tokens and WurdaAccent.blue resolves light/dark accurately")
    func accentPresetsResolve() throws {
        let red = WurdaAccent.red
        #expect(red.accentLightHex == WurdaColorTokens.accent.lightHex)
        #expect(red.accentDarkHex == WurdaColorTokens.accent.darkHex)
        #expect(red.accentHoverLightHex == WurdaColorTokens.accentHover.lightHex)
        #expect(red.accentHoverDarkHex == WurdaColorTokens.accentHover.darkHex)
        #expect(red.onAccentLightHex == WurdaColorTokens.onAccent.lightHex)
        #expect(red.onAccentDarkHex == WurdaColorTokens.onAccent.darkHex)
        #expect(red.runePanelLinkLightHex == WurdaColorTokens.runePanelLink.lightHex)
        #expect(red.runePanelLinkDarkHex == WurdaColorTokens.runePanelLink.darkHex)
        #expect(red.focusLightHex == WurdaColorTokens.focus.lightHex)
        #expect(red.focusDarkHex == WurdaColorTokens.focus.darkHex)

        let blue = WurdaAccent.blue
        #expect(blue.accentLightHex == "#1F5673")
        #expect(blue.accentDarkHex == "#8DBBD6")
        #expect(blue.accentHoverLightHex == "#153D52")
        #expect(blue.accentHoverDarkHex == "#A9CFE3")
        #expect(blue.onAccentLightHex == "#FFFFFF")
        #expect(blue.onAccentDarkHex == "#161513")
        #expect(blue.runePanelLinkLightHex == "#A9CFE3")
        #expect(blue.runePanelLinkDarkHex == "#A9CFE3")

        #if canImport(AppKit)
        let checks: [(NSColor, String, String)] = [
            (blue.accentNSColor, blue.accentLightHex, blue.accentDarkHex),
            (blue.accentHoverNSColor, blue.accentHoverLightHex, blue.accentHoverDarkHex),
            (blue.onAccentNSColor, blue.onAccentLightHex, blue.onAccentDarkHex),
            (blue.runePanelLinkNSColor, blue.runePanelLinkLightHex, blue.runePanelLinkDarkHex),
            (blue.focusNSColor, blue.focusLightHex, blue.focusDarkHex),
        ]
        for (color, lightHex, darkHex) in checks {
            let expectedLight = Self.parseHex(lightHex)
            let expectedDark = Self.parseHex(darkHex)
            var lightResolved: NSColor?
            var darkResolved: NSColor?
            NSAppearance(named: .aqua)?.performAsCurrentDrawingAppearance {
                lightResolved = color.usingColorSpace(.sRGB)
            }
            NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
                darkResolved = color.usingColorSpace(.sRGB)
            }
            let light = try #require(lightResolved)
            let dark = try #require(darkResolved)
            #expect(abs(light.redComponent - expectedLight.r) < 0.004)
            #expect(abs(light.greenComponent - expectedLight.g) < 0.004)
            #expect(abs(light.blueComponent - expectedLight.b) < 0.004)
            #expect(abs(dark.redComponent - expectedDark.r) < 0.004)
            #expect(abs(dark.greenComponent - expectedDark.g) < 0.004)
            #expect(abs(dark.blueComponent - expectedDark.b) < 0.004)
        }
        #elseif canImport(UIKit) && !os(watchOS)
        let checks: [(UIColor, String, String)] = [
            (blue.accentUIColor, blue.accentLightHex, blue.accentDarkHex),
            (blue.accentHoverUIColor, blue.accentHoverLightHex, blue.accentHoverDarkHex),
            (blue.onAccentUIColor, blue.onAccentLightHex, blue.onAccentDarkHex),
            (blue.runePanelLinkUIColor, blue.runePanelLinkLightHex, blue.runePanelLinkDarkHex),
            (blue.focusUIColor, blue.focusLightHex, blue.focusDarkHex),
        ]
        for (color, lightHex, darkHex) in checks {
            let expectedLight = Self.parseHex(lightHex)
            let expectedDark = Self.parseHex(darkHex)
            let light = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            let dark = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
            var lr: CGFloat = 0, lg: CGFloat = 0, lb: CGFloat = 0, la: CGFloat = 0
            var dr: CGFloat = 0, dg: CGFloat = 0, db: CGFloat = 0, da: CGFloat = 0
            light.getRed(&lr, green: &lg, blue: &lb, alpha: &la)
            dark.getRed(&dr, green: &dg, blue: &db, alpha: &da)
            #expect(abs(lr - expectedLight.r) < 0.004)
            #expect(abs(lg - expectedLight.g) < 0.004)
            #expect(abs(lb - expectedLight.b) < 0.004)
            #expect(abs(dr - expectedDark.r) < 0.004)
            #expect(abs(dg - expectedDark.g) < 0.004)
            #expect(abs(db - expectedDark.b) < 0.004)
        }
        #endif
    }

    @Test("Red and blue accent presets pass WCAG 2.1 AA contrast on all surfaces")
    func accentContrastAA() {
        let lightBgs = [
            WurdaColorTokens.bgPage.lightHex,
            WurdaColorTokens.bgSurface.lightHex,
            WurdaColorTokens.bgCard.lightHex,
            WurdaColorTokens.bgHover.lightHex,
        ]
        let darkBgs = [
            WurdaColorTokens.bgPage.darkHex,
            WurdaColorTokens.bgSurface.darkHex,
            WurdaColorTokens.bgCard.darkHex,
            WurdaColorTokens.bgHover.darkHex,
        ]
        for accent in [WurdaAccent.red, WurdaAccent.blue] {
            for bg in lightBgs {
                #expect(Self.contrastRatio(accent.accentLightHex, bg) >= 4.5)
                #expect(Self.contrastRatio(accent.accentHoverLightHex, bg) >= 4.5)
            }
            for bg in darkBgs {
                #expect(Self.contrastRatio(accent.accentDarkHex, bg) >= 4.5)
                #expect(Self.contrastRatio(accent.accentHoverDarkHex, bg) >= 4.5)
            }
            #expect(Self.contrastRatio(accent.onAccentLightHex, accent.accentLightHex) >= 4.5)
            #expect(Self.contrastRatio(accent.onAccentLightHex, accent.accentHoverLightHex) >= 4.5)
            #expect(Self.contrastRatio(accent.onAccentDarkHex, accent.accentDarkHex) >= 4.5)
            #expect(Self.contrastRatio(accent.onAccentDarkHex, accent.accentHoverDarkHex) >= 4.5)
            #expect(Self.contrastRatio(accent.runePanelLinkLightHex, WurdaColorTokens.runePanelBg.lightHex) >= 4.5)
            #expect(Self.contrastRatio(accent.runePanelLinkLightHex, WurdaColorTokens.runePanelHover.lightHex) >= 4.5)
            #expect(Self.contrastRatio(accent.runePanelLinkDarkHex, WurdaColorTokens.runePanelBg.darkHex) >= 4.5)
            #expect(Self.contrastRatio(accent.runePanelLinkDarkHex, WurdaColorTokens.runePanelHover.darkHex) >= 4.5)
        }
    }
}
