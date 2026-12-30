import CoreText
import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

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

    /// Creates a CoreText font descriptor for a runic face that cascades missing glyphs to Noto Sans Runic.
    public static func runicCTFontDescriptor(
        _ face: WurdaFontFace = WurdaFonts.wurdaRunes,
        size: CGFloat
    ) -> CTFontDescriptor {
        WurdaFonts.registerAll()
        let fallback = CTFontDescriptorCreateWithNameAndSize(
            WurdaFonts.notoSansRunic.postScriptName as CFString,
            0
        )
        let attrs: [CFString: Any] = [
            kCTFontNameAttribute: face.postScriptName as CFString,
            kCTFontCascadeListAttribute: [fallback] as CFArray,
        ]
        return CTFontDescriptorCreateWithAttributes(attrs as CFDictionary)
    }

    /// Creates a CoreText font for runic text with Noto Sans Runic explicitly configured as fallback.
    public static func runicCTFont(
        _ face: WurdaFontFace = WurdaFonts.wurdaRunes,
        size: CGFloat
    ) -> CTFont {
        CTFontCreateWithFontDescriptor(runicCTFontDescriptor(face, size: size), size, nil)
    }

    #if canImport(UIKit)
    /// Creates a UIKit font for runic text with Noto Sans Runic explicitly configured as fallback.
    public static func runicUIFont(
        _ face: WurdaFontFace = WurdaFonts.wurdaRunes,
        size: CGFloat,
        textStyle: UIFont.TextStyle? = nil
    ) -> UIFont {
        let base = UIFont(descriptor: runicCTFontDescriptor(face, size: size), size: size)
        if let textStyle {
            return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: base)
        }
        return base
    }
    #endif

    #if canImport(AppKit)
    /// Creates an AppKit font for runic text with Noto Sans Runic explicitly configured as fallback.
    public static func runicNSFont(
        _ face: WurdaFontFace = WurdaFonts.wurdaRunes,
        size: CGFloat
    ) -> NSFont {
        let descriptor = runicCTFontDescriptor(face, size: size) as NSFontDescriptor
        return NSFont(descriptor: descriptor, size: size) ?? (runicCTFont(face, size: size) as NSFont)
    }
    #endif

    /// Creates a SwiftUI runic font with Noto Sans Runic explicitly configured as fallback.
    /// For live Dynamic Type updates inside SwiftUI views, prefer `.wurdaRunicFont(...)` or `.wurdaRunePanelFont(...)`.
    public static func runicFont(
        _ face: WurdaFontFace = WurdaFonts.wurdaRunes,
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle = .body
    ) -> Font {
        #if canImport(UIKit)
        let uiStyle: UIFont.TextStyle = Self.uiTextStyle(for: textStyle)
        return Font(runicUIFont(face, size: size, textStyle: uiStyle))
        #else
        return Font(runicCTFont(face, size: size))
        #endif
    }

    #if canImport(UIKit)
    private static func uiTextStyle(for textStyle: Font.TextStyle) -> UIFont.TextStyle {
        switch textStyle {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
    #endif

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
        runicFont(WurdaFonts.wurdaRunes, size: WurdaFontMetrics.runePanelSize, relativeTo: .largeTitle)
    }

    public static func runePanel(fontName: String) -> Font {
        .custom(fontName, size: WurdaFontMetrics.runePanelSize, relativeTo: .largeTitle)
    }

    public static var runePanelCompact: Font {
        runicFont(WurdaFonts.wurdaRunes, size: WurdaFontMetrics.runePanelCompactSize, relativeTo: .title)
    }

    public static func runePanelCompact(fontName: String) -> Font {
        .custom(fontName, size: WurdaFontMetrics.runePanelCompactSize, relativeTo: .title)
    }

    public static func runeInline(baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        runicFont(WurdaFonts.wurdaRunes, size: baseSize * WurdaFontMetrics.runeInlineScale, relativeTo: textStyle)
    }

    public static func runeInline(fontName: String, baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        .custom(fontName, size: baseSize * WurdaFontMetrics.runeInlineScale, relativeTo: textStyle)
    }

    public static func gothic(size: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        custom(WurdaFonts.notoSansGothic, size: size, relativeTo: textStyle)
    }
}

private struct ScaledRunicFontModifier: ViewModifier {
    let face: WurdaFontFace
    let trackingEm: CGFloat
    @ScaledMetric private var scaledSize: CGFloat

    init(face: WurdaFontFace, baseSize: CGFloat, relativeTo textStyle: Font.TextStyle, trackingEm: CGFloat = 0) {
        self.face = face
        self.trackingEm = trackingEm
        self._scaledSize = ScaledMetric(wrappedValue: baseSize, relativeTo: textStyle)
    }

    func body(content: Content) -> some View {
        let base = content.font(Font(WurdaTypography.runicCTFont(face, size: scaledSize)))
        if trackingEm != 0 {
            base.tracking(scaledSize * trackingEm)
        } else {
            base
        }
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

    /// Sets the bundled Wurda Runes font with Noto Sans Runic fallback (or a custom runic PostScript font name) and rune-panel tracking.
    @ViewBuilder
    func wurdaRunePanelFont(compact: Bool = true, fontName: String? = nil) -> some View {
        let size = compact ? WurdaFontMetrics.runePanelCompactSize : WurdaFontMetrics.runePanelSize
        if let fontName {
            let font = compact ? WurdaTypography.runePanelCompact(fontName: fontName) : WurdaTypography.runePanel(fontName: fontName)
            self
                .font(font)
                .tracking(size * WurdaFontMetrics.runePanelTrackingEm)
        } else {
            self.modifier(
                ScaledRunicFontModifier(
                    face: WurdaFonts.wurdaRunes,
                    baseSize: size,
                    relativeTo: compact ? .title : .largeTitle,
                    trackingEm: WurdaFontMetrics.runePanelTrackingEm
                )
            )
        }
    }

    /// Sets the bundled Wurda Runes font with Noto Sans Runic fallback (or a custom runic PostScript font name) for inline runes.
    @ViewBuilder
    func wurdaRunicFont(baseSize: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body, fontName: String? = nil) -> some View {
        if let fontName {
            self.font(WurdaTypography.runeInline(fontName: fontName, baseSize: baseSize, relativeTo: textStyle))
        } else {
            self.modifier(
                ScaledRunicFontModifier(
                    face: WurdaFonts.wurdaRunes,
                    baseSize: baseSize * WurdaFontMetrics.runeInlineScale,
                    relativeTo: textStyle
                )
            )
        }
    }

    /// Sets the bundled Noto Sans Gothic font explicitly for Gothic script text.
    func wurdaGothicFont(size: CGFloat = WurdaFontMetrics.bodySize, relativeTo textStyle: Font.TextStyle = .body) -> some View {
        self.font(WurdaTypography.gothic(size: size, relativeTo: textStyle))
    }
}
