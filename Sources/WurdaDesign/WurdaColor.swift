import SwiftUI

/// Semantic color tokens backed by light and dark appearances in `Colors.xcassets`.
public enum WurdaColor {
    public static let bgPage = color(WurdaColorTokens.bgPage)
    public static let bgSurface = color(WurdaColorTokens.bgSurface)
    public static let bgCard = color(WurdaColorTokens.bgCard)
    public static let bgHover = color(WurdaColorTokens.bgHover)
    public static let border = color(WurdaColorTokens.border)
    public static let textPrimary = color(WurdaColorTokens.textPrimary)
    public static let textSecondary = color(WurdaColorTokens.textSecondary)
    public static let textMuted = color(WurdaColorTokens.textMuted)
    public static let accent = color(WurdaColorTokens.accent)
    public static let accentHover = color(WurdaColorTokens.accentHover)
    public static let onAccent = color(WurdaColorTokens.onAccent)
    public static let runePanelBg = color(WurdaColorTokens.runePanelBg)
    public static let runePanelFg = color(WurdaColorTokens.runePanelFg)
    public static let runePanelMeta = color(WurdaColorTokens.runePanelMeta)
    public static let runePanelLink = color(WurdaColorTokens.runePanelLink)
    public static let runePanelHover = color(WurdaColorTokens.runePanelHover)
    public static let labelAttestedBg = color(WurdaColorTokens.labelAttestedBg)
    public static let labelAttestedFg = color(WurdaColorTokens.labelAttestedFg)
    public static let labelReconstructedBg = color(WurdaColorTokens.labelReconstructedBg)
    public static let labelReconstructedFg = color(WurdaColorTokens.labelReconstructedFg)
    public static let navActiveBg = color(WurdaColorTokens.navActiveBg)
    public static let navActiveFg = color(WurdaColorTokens.navActiveFg)
    public static let focus = color(WurdaColorTokens.focus)

    public static func color(_ spec: WurdaColorTokenSpec) -> Color {
        Color(spec.assetName, bundle: .module)
    }

    public static var bundle: Bundle {
        .module
    }
}
