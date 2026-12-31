import CoreGraphics
import SwiftUI
import WurdaDesign

/// Resolved CoreGraphics palette for light and dark map rendering.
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
    public let isDark: Bool

    public static func resolve(isDark: Bool, accent: WurdaAccent) -> WurdaMapPalette {
        if isDark {
            let accentHex = accent.accentDarkHex
            return WurdaMapPalette(
                sea: cgColor(hex: "#121413"),
                land: cgColor(hex: "#26241F"),
                coast: cgColor(hex: "#47433A"),
                lake: cgColor(hex: "#121413"),
                accent: cgColor(hex: accentHex),
                earlier: cgColor(hex: "#9C968A"),
                labelCountry: cgColor(hex: "#9C968A"),
                labelPlace: cgColor(hex: "#EFEBE3"),
                labelHalo: cgColor(hex: "#26241F"),
                ring: cgColor(hex: "#EFEBE3"),
                isDark: true
            )
        } else {
            let accentHex = accent.accentLightHex
            return WurdaMapPalette(
                sea: cgColor(hex: "#E7E9E6"),
                land: cgColor(hex: "#FBFAF7"),
                coast: cgColor(hex: "#CFC9BC"),
                lake: cgColor(hex: "#E7E9E6"),
                accent: cgColor(hex: accentHex),
                earlier: cgColor(hex: "#6B675E"),
                labelCountry: cgColor(hex: "#6B675E"),
                labelPlace: cgColor(hex: "#1E1D1A"),
                labelHalo: cgColor(hex: "#FBFAF7"),
                ring: cgColor(hex: "#1E1D1A"),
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
