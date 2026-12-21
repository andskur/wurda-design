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

    @Test("Noto Sans Runic covers all 24 Elder Futhark and 16 Younger Futhark runes")
    func runicGlyphCoverage() {
        WurdaFonts.registerAll()
        let font = CTFontCreateWithName(WurdaFonts.notoSansRunic.postScriptName as CFString, 24, nil)
        let elder = "ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ"
        let younger = "ᚠᚢᚦᚬᚱᚴᚼᚾᛁᛅᛋᛏᛒᛘᛚᛦ"
        #expect(elder.unicodeScalars.count == 24)
        #expect(younger.unicodeScalars.count == 16)
        #expect(Self.missingCodepoints(in: font, text: elder).isEmpty)
        #expect(Self.missingCodepoints(in: font, text: younger).isEmpty)
    }

    @Test("Source Serif 4 covers Latin Extended letters and combining marks, and Gothic covers sample text")
    func lemmaAndGothicGlyphCoverage() {
        WurdaFonts.registerAll()
        let serif = CTFontCreateWithName(WurdaFonts.sourceSerifRegular.postScriptName as CFString, 16, nil)
        #expect(Self.missingCodepoints(in: serif, text: WurdaTypography.lemmaDisplayString("ǫǭǫ\u{0302}ąōūþð\u{0302}\u{0328}")).isEmpty)
        let gothic = CTFontCreateWithName(WurdaFonts.notoSansGothic.postScriptName as CFString, 16, nil)
        #expect(Self.missingCodepoints(in: gothic, text: "𐍅𐌿𐌻𐍆𐍃").isEmpty)
    }
}
