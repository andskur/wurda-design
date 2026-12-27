import SwiftUI

/// Dynamic Type text styles built with bundled fonts.
/// Runic and Gothic text always set their bundled font explicitly.
public enum WurdaTypography {
    /// Normalizes lemma and form text to NFD so Source Serif 4 4.005R shapes
    /// precomposed U+01EB and U+01ED via its bundled GPOS mark anchors without fallback.
    public static func lemmaDisplayString(_ text: String) -> String {
        text.decomposedStringWithCanonicalMapping
    }

    public static func custom(
        _ face: WurdaFontFace,
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle
    ) -> Font {
        WurdaFonts.registerAll()
        return .custom(face.postScriptName, size: size, relativeTo: textStyle)
    }

    public static var headword: Font {
        custom(WurdaFonts.sourceSerifSemibold, size: WurdaFontMetrics.headwordSize, relativeTo: .largeTitle)
    }

    public static var headwordCompact: Font {
        custom(WurdaFonts.sourceSerifSemibold, size: WurdaFontMetrics.headwordCompactSize, relativeTo: .largeTitle)
    }

    public static var title: Font {
        custom(WurdaFonts.interBold, size: WurdaFontMetrics.titleSize, relativeTo: .title)
    }

    public static var heading: Font {
        custom(WurdaFonts.interSemiBold, size: WurdaFontMetrics.headingSize, relativeTo: .title3)
    }

    public static var lemmaList: Font {
        custom(WurdaFonts.sourceSerifSemibold, size: WurdaFontMetrics.lemmaListSize, relativeTo: .title3)
    }

    public static var lemmaForm: Font {
        custom(WurdaFonts.sourceSerifRegular, size: WurdaFontMetrics.bodySize, relativeTo: .body)
    }

    public static var lemmaItalic: Font {
        custom(WurdaFonts.sourceSerifItalic, size: WurdaFontMetrics.bodySize, relativeTo: .body)
    }

    public static var body: Font {
        custom(WurdaFonts.interRegular, size: WurdaFontMetrics.bodySize, relativeTo: .body)
    }

    public static var bodyMedium: Font {
        custom(WurdaFonts.interMedium, size: WurdaFontMetrics.bodySize, relativeTo: .body)
    }

    public static var bodySemibold: Font {
        custom(WurdaFonts.interSemiBold, size: WurdaFontMetrics.bodySize, relativeTo: .body)
    }

    public static var small: Font {
        custom(WurdaFonts.interRegular, size: WurdaFontMetrics.smallSize, relativeTo: .footnote)
    }

    public static var label: Font {
        custom(WurdaFonts.interSemiBold, size: WurdaFontMetrics.labelSize, relativeTo: .caption)
    }

    public static var sectionHeading: Font {
        custom(WurdaFonts.interSemiBold, size: WurdaFontMetrics.sectionHeadingSize, relativeTo: .footnote)
    }

    public static var runePanel: Font {
        custom(WurdaFonts.notoSansRunic, size: WurdaFontMetrics.runePanelSize, relativeTo: .largeTitle)
    }

    public static func runePanel(fontName: String) -> Font {
        .custom(fontName, size: WurdaFontMetrics.runePanelSize, relativeTo: .largeTitle)
    }

    public static var runePanelCompact: Font {
        custom(WurdaFonts.notoSansRunic, size: WurdaFontMetrics.runePanelCompactSize, relativeTo: .title)
    }

    public static func runePanelCompact(fontName: String) -> Font {
        .custom(fontName, size: WurdaFontMetrics.runePanelCompactSize, relativeTo: .title)
    }

    public static func runeInline(baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        custom(WurdaFonts.notoSansRunic, size: baseSize * WurdaFontMetrics.runeInlineScale, relativeTo: textStyle)
    }

    public static func runeInline(fontName: String, baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        .custom(fontName, size: baseSize * WurdaFontMetrics.runeInlineScale, relativeTo: textStyle)
    }

    public static func gothic(size: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        custom(WurdaFonts.notoSansGothic, size: size, relativeTo: textStyle)
    }
}

public extension View {
    /// Applies uppercase tracked muted styling for section headings.
    func wurdaSectionHeadingStyle() -> some View {
        self
            .font(WurdaTypography.sectionHeading)
            .textCase(.uppercase)
            .tracking(WurdaFontMetrics.sectionHeadingSize * WurdaFontMetrics.sectionHeadingTrackingEm)
            .foregroundStyle(WurdaColor.textMuted)
    }

    /// Sets the bundled Noto Sans Runic font (or a custom runic PostScript font name) explicitly with rune-panel tracking.
    func wurdaRunePanelFont(compact: Bool = true, fontName: String? = nil) -> some View {
        let size = compact ? WurdaFontMetrics.runePanelCompactSize : WurdaFontMetrics.runePanelSize
        let font: Font
        if let fontName {
            font = compact ? WurdaTypography.runePanelCompact(fontName: fontName) : WurdaTypography.runePanel(fontName: fontName)
        } else {
            font = compact ? WurdaTypography.runePanelCompact : WurdaTypography.runePanel
        }
        return self
            .font(font)
            .tracking(size * WurdaFontMetrics.runePanelTrackingEm)
    }

    /// Sets the bundled Noto Sans Runic font (or a custom runic PostScript font name) explicitly for inline runes.
    func wurdaRunicFont(baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body, fontName: String? = nil) -> some View {
        if let fontName {
            return self.font(WurdaTypography.runeInline(fontName: fontName, baseSize: baseSize, relativeTo: textStyle))
        }
        return self.font(WurdaTypography.runeInline(baseSize: baseSize, relativeTo: textStyle))
    }

    /// Sets the bundled Noto Sans Gothic font explicitly for Gothic script text.
    func wurdaGothicFont(size: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> some View {
        self.font(WurdaTypography.gothic(size: size, relativeTo: textStyle))
    }
}
