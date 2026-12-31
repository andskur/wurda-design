import CoreGraphics
import Foundation
import WurdaDesign

/// Resolved CoreGraphics palette for light and dark map rendering.
/// Reuses `WurdaColorTokens` for land, text, halo, and ring colors; only the subtle
/// sea and coast tints (not present in the core UI token set) remain map-specific.
public struct WurdaMapPalette: Sendable, Equatable {
    public let sea: CGColor
    public let land: CGColor
    public let coast: CGColor
    public let lake: CGColor
    public let accent: CGColor
    public let earlier: CGColor
    public let labelCountry: CGColor
    public let labelPlace: CGColor
    public let labelHalo: CGColor
    public let ring: CGColor
    public let tooltipBg: CGColor
    public let tooltipBorder: CGColor
    public let tooltipFg: CGColor
    public let isDark: Bool

    public static func resolve(isDark: Bool, accent: WurdaAccent) -> WurdaMapPalette {
        if isDark {
            let land = cgColor(hex: "#26241F")
            let sea = cgColor(hex: "#121413")
            let coast = cgColor(hex: "#47433A")
            let textPrimary = cgColor(hex: WurdaColorTokens.textPrimary.darkHex)
            let textMuted = cgColor(hex: WurdaColorTokens.textMuted.darkHex)
            return WurdaMapPalette(
                sea: sea,
                land: land,
                coast: coast,
                lake: sea,
                accent: cgColor(hex: accent.accentDarkHex),
                earlier: textMuted,
                labelCountry: textMuted,
                labelPlace: textPrimary,
                labelHalo: land,
                ring: textPrimary,
                tooltipBg: cgColor(hex: WurdaColorTokens.bgCard.darkHex),
                tooltipBorder: cgColor(hex: WurdaColorTokens.border.darkHex),
                tooltipFg: textPrimary,
                isDark: true
            )
        } else {
            let land = cgColor(hex: WurdaColorTokens.bgSurface.lightHex)
            let sea = cgColor(hex: "#E7E9E6")
            let coast = cgColor(hex: "#CFC9BC")
            let textPrimary = cgColor(hex: WurdaColorTokens.textPrimary.lightHex)
            let textMuted = cgColor(hex: WurdaColorTokens.textMuted.lightHex)
            return WurdaMapPalette(
                sea: sea,
                land: land,
                coast: coast,
                lake: sea,
                accent: cgColor(hex: accent.accentLightHex),
                earlier: textMuted,
                labelCountry: textMuted,
                labelPlace: textPrimary,
                labelHalo: land,
                ring: textPrimary,
                tooltipBg: cgColor(hex: WurdaColorTokens.bgCard.lightHex),
                tooltipBorder: cgColor(hex: WurdaColorTokens.border.lightHex),
                tooltipFg: textPrimary,
                isDark: false
            )
        }
    }

    static func cgColor(hex: String) -> CGColor {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        return CGColor(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }

    public static func == (lhs: WurdaMapPalette, rhs: WurdaMapPalette) -> Bool {
        lhs.isDark == rhs.isDark
            && lhs.accent == rhs.accent
            && lhs.sea == rhs.sea
            && lhs.land == rhs.land
    }
}
