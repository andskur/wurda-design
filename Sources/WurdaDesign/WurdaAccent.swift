import SwiftUI

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

/// Configurable accent palette passed through the SwiftUI environment via `.wurdaAccent(_:)`.
///
/// The default `.red` preset uses the existing asset-catalog color tokens directly so
/// default appearances remain identical across all platforms.
public struct WurdaAccent: Sendable, Equatable {
    public let accentLightHex: String
    public let accentDarkHex: String
    public let accentHoverLightHex: String
    public let accentHoverDarkHex: String
    public let onAccentLightHex: String
    public let onAccentDarkHex: String
    public let runePanelLinkLightHex: String
    public let runePanelLinkDarkHex: String
    public let focusLightHex: String
    public let focusDarkHex: String

    private let usesDefaultRedAssets: Bool

    public init(
        accentLightHex: String,
        accentDarkHex: String,
        accentHoverLightHex: String,
        accentHoverDarkHex: String,
        onAccentLightHex: String = "#FFFFFF",
        onAccentDarkHex: String = "#161513",
        runePanelLinkLightHex: String,
        runePanelLinkDarkHex: String,
        focusLightHex: String? = nil,
        focusDarkHex: String? = nil
    ) {
        self.accentLightHex = accentLightHex
        self.accentDarkHex = accentDarkHex
        self.accentHoverLightHex = accentHoverLightHex
        self.accentHoverDarkHex = accentHoverDarkHex
        self.onAccentLightHex = onAccentLightHex
        self.onAccentDarkHex = onAccentDarkHex
        self.runePanelLinkLightHex = runePanelLinkLightHex
        self.runePanelLinkDarkHex = runePanelLinkDarkHex
        self.focusLightHex = focusLightHex ?? accentLightHex
        self.focusDarkHex = focusDarkHex ?? accentDarkHex
        self.usesDefaultRedAssets = false
    }

    private init(
        usesDefaultRedAssets: Bool,
        accentLightHex: String,
        accentDarkHex: String,
        accentHoverLightHex: String,
        accentHoverDarkHex: String,
        onAccentLightHex: String,
        onAccentDarkHex: String,
        runePanelLinkLightHex: String,
        runePanelLinkDarkHex: String,
        focusLightHex: String,
        focusDarkHex: String
    ) {
        self.usesDefaultRedAssets = usesDefaultRedAssets
        self.accentLightHex = accentLightHex
        self.accentDarkHex = accentDarkHex
        self.accentHoverLightHex = accentHoverLightHex
        self.accentHoverDarkHex = accentHoverDarkHex
        self.onAccentLightHex = onAccentLightHex
        self.onAccentDarkHex = onAccentDarkHex
        self.runePanelLinkLightHex = runePanelLinkLightHex
        self.runePanelLinkDarkHex = runePanelLinkDarkHex
        self.focusLightHex = focusLightHex
        self.focusDarkHex = focusDarkHex
    }

    /// Default Wurda red accent, backed by `Colors.xcassets`.
    public static let red = WurdaAccent(
        usesDefaultRedAssets: true,
        accentLightHex: WurdaColorTokens.accent.lightHex,
        accentDarkHex: WurdaColorTokens.accent.darkHex,
        accentHoverLightHex: WurdaColorTokens.accentHover.lightHex,
        accentHoverDarkHex: WurdaColorTokens.accentHover.darkHex,
        onAccentLightHex: WurdaColorTokens.onAccent.lightHex,
        onAccentDarkHex: WurdaColorTokens.onAccent.darkHex,
        runePanelLinkLightHex: WurdaColorTokens.runePanelLink.lightHex,
        runePanelLinkDarkHex: WurdaColorTokens.runePanelLink.darkHex,
        focusLightHex: WurdaColorTokens.focus.lightHex,
        focusDarkHex: WurdaColorTokens.focus.darkHex
    )

    /// Blue accent preset meeting WCAG 2.1 AA contrast across light and dark surfaces.
    public static let blue = WurdaAccent(
        accentLightHex: "#1F5673",
        accentDarkHex: "#8DBBD6",
        accentHoverLightHex: "#153D52",
        accentHoverDarkHex: "#A9CFE3",
        onAccentLightHex: "#FFFFFF",
        onAccentDarkHex: "#161513",
        runePanelLinkLightHex: "#A9CFE3",
        runePanelLinkDarkHex: "#A9CFE3",
        focusLightHex: "#1F5673",
        focusDarkHex: "#8DBBD6"
    )

    public var accent: Color {
        if usesDefaultRedAssets { return WurdaColor.accent }
        return dynamicColor(lightHex: accentLightHex, darkHex: accentDarkHex)
    }

    public var accentHover: Color {
        if usesDefaultRedAssets { return WurdaColor.accentHover }
        return dynamicColor(lightHex: accentHoverLightHex, darkHex: accentHoverDarkHex)
    }

    public var onAccent: Color {
        if usesDefaultRedAssets { return WurdaColor.onAccent }
        return dynamicColor(lightHex: onAccentLightHex, darkHex: onAccentDarkHex)
    }

    public var runePanelLink: Color {
        if usesDefaultRedAssets { return WurdaColor.runePanelLink }
        return dynamicColor(lightHex: runePanelLinkLightHex, darkHex: runePanelLinkDarkHex)
    }

    public var focus: Color {
        if usesDefaultRedAssets { return WurdaColor.focus }
        return dynamicColor(lightHex: focusLightHex, darkHex: focusDarkHex)
    }

    public var darkAccent: Color { Self.sRGBColor(hex: accentDarkHex) }
    public var darkAccentHover: Color { Self.sRGBColor(hex: accentHoverDarkHex) }
    public var darkOnAccent: Color { Self.sRGBColor(hex: onAccentDarkHex) }
    public var darkRunePanelLink: Color { Self.sRGBColor(hex: runePanelLinkDarkHex) }
    public var darkFocus: Color { Self.sRGBColor(hex: focusDarkHex) }

    #if canImport(UIKit) && !os(watchOS)
    public var accentUIColor: UIColor {
        if usesDefaultRedAssets, let color = UIColor(named: WurdaColorTokens.accent.assetName, in: WurdaColor.bundle, compatibleWith: nil) {
            return color
        }
        return Self.dynamicUIColor(lightHex: accentLightHex, darkHex: accentDarkHex)
    }

    public var accentHoverUIColor: UIColor {
        if usesDefaultRedAssets, let color = UIColor(named: WurdaColorTokens.accentHover.assetName, in: WurdaColor.bundle, compatibleWith: nil) {
            return color
        }
        return Self.dynamicUIColor(lightHex: accentHoverLightHex, darkHex: accentHoverDarkHex)
    }

    public var onAccentUIColor: UIColor {
        if usesDefaultRedAssets, let color = UIColor(named: WurdaColorTokens.onAccent.assetName, in: WurdaColor.bundle, compatibleWith: nil) {
            return color
        }
        return Self.dynamicUIColor(lightHex: onAccentLightHex, darkHex: onAccentDarkHex)
    }

    public var runePanelLinkUIColor: UIColor {
        if usesDefaultRedAssets, let color = UIColor(named: WurdaColorTokens.runePanelLink.assetName, in: WurdaColor.bundle, compatibleWith: nil) {
            return color
        }
        return Self.dynamicUIColor(lightHex: runePanelLinkLightHex, darkHex: runePanelLinkDarkHex)
    }

    public var focusUIColor: UIColor {
        if usesDefaultRedAssets, let color = UIColor(named: WurdaColorTokens.focus.assetName, in: WurdaColor.bundle, compatibleWith: nil) {
            return color
        }
        return Self.dynamicUIColor(lightHex: focusLightHex, darkHex: focusDarkHex)
    }
    #endif

    #if canImport(AppKit)
    public var accentNSColor: NSColor {
        if usesDefaultRedAssets, let color = NSColor(named: WurdaColorTokens.accent.assetName, bundle: WurdaColor.bundle) {
            return color
        }
        return Self.dynamicNSColor(lightHex: accentLightHex, darkHex: accentDarkHex)
    }

    public var accentHoverNSColor: NSColor {
        if usesDefaultRedAssets, let color = NSColor(named: WurdaColorTokens.accentHover.assetName, bundle: WurdaColor.bundle) {
            return color
        }
        return Self.dynamicNSColor(lightHex: accentHoverLightHex, darkHex: accentHoverDarkHex)
    }

    public var onAccentNSColor: NSColor {
        if usesDefaultRedAssets, let color = NSColor(named: WurdaColorTokens.onAccent.assetName, bundle: WurdaColor.bundle) {
            return color
        }
        return Self.dynamicNSColor(lightHex: onAccentLightHex, darkHex: onAccentDarkHex)
    }

    public var runePanelLinkNSColor: NSColor {
        if usesDefaultRedAssets, let color = NSColor(named: WurdaColorTokens.runePanelLink.assetName, bundle: WurdaColor.bundle) {
            return color
        }
        return Self.dynamicNSColor(lightHex: runePanelLinkLightHex, darkHex: runePanelLinkDarkHex)
    }

    public var focusNSColor: NSColor {
        if usesDefaultRedAssets, let color = NSColor(named: WurdaColorTokens.focus.assetName, bundle: WurdaColor.bundle) {
            return color
        }
        return Self.dynamicNSColor(lightHex: focusLightHex, darkHex: focusDarkHex)
    }
    #endif

    private func dynamicColor(lightHex: String, darkHex: String) -> Color {
        #if canImport(AppKit)
        return Color(nsColor: Self.dynamicNSColor(lightHex: lightHex, darkHex: darkHex))
        #elseif canImport(UIKit) && !os(watchOS)
        return Color(uiColor: Self.dynamicUIColor(lightHex: lightHex, darkHex: darkHex))
        #else
        return Self.sRGBColor(hex: darkHex)
        #endif
    }

    private static func parseHex(_ hex: String) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        return (
            CGFloat((value >> 16) & 0xFF) / 255.0,
            CGFloat((value >> 8) & 0xFF) / 255.0,
            CGFloat(value & 0xFF) / 255.0
        )
    }

    private static func sRGBColor(hex: String) -> Color {
        let rgb = parseHex(hex)
        return Color(.sRGB, red: Double(rgb.r), green: Double(rgb.g), blue: Double(rgb.b), opacity: 1.0)
    }

    #if canImport(UIKit) && !os(watchOS)
    private static func dynamicUIColor(lightHex: String, darkHex: String) -> UIColor {
        let light = parseHex(lightHex)
        let dark = parseHex(darkHex)
        return UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: rgb.r, green: rgb.g, blue: rgb.b, alpha: 1.0)
        }
    }
    #endif

    #if canImport(AppKit)
    private static func dynamicNSColor(lightHex: String, darkHex: String) -> NSColor {
        let light = parseHex(lightHex)
        let dark = parseHex(darkHex)
        return NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let rgb = isDark ? dark : light
            return NSColor(srgbRed: rgb.r, green: rgb.g, blue: rgb.b, alpha: 1.0)
        }
    }
    #endif
}

private struct WurdaAccentEnvironmentKey: EnvironmentKey {
    static let defaultValue: WurdaAccent = .red
}

public extension EnvironmentValues {
    var wurdaAccent: WurdaAccent {
        get { self[WurdaAccentEnvironmentKey.self] }
        set { self[WurdaAccentEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// Sets the active Wurda accent palette for this view hierarchy and applies `.tint(_:)`.
    func wurdaAccent(_ accent: WurdaAccent) -> some View {
        self
            .environment(\.wurdaAccent, accent)
            .tint(accent.accent)
    }
}
