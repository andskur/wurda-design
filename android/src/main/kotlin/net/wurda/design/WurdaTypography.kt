package net.wurda.design

import android.content.Context
import android.graphics.Typeface
import android.graphics.fonts.Font as PlatformFont
import android.graphics.fonts.FontFamily as PlatformFontFamily
import android.os.Build
import androidx.compose.material3.Typography
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import java.text.Normalizer
import net.wurda.design.generated.WurdaFontMetricsSp

/**
 * Normalizes lemma and form text to NFD so Source Serif 4 4.005R shapes
 * precomposed U+01EB and U+01ED via its bundled GPOS mark anchors without fallback.
 */
fun normalizeLemmaForDisplay(text: String): String =
    Normalizer.normalize(text, Normalizer.Form.NFD)

val WurdaUiFontFamily = FontFamily(
    Font(R.font.inter_regular, weight = FontWeight.Normal),
    Font(R.font.inter_medium, weight = FontWeight.Medium),
    Font(R.font.inter_semibold, weight = FontWeight.SemiBold),
    Font(R.font.inter_bold, weight = FontWeight.Bold),
)

val WurdaLemmaFontFamily = FontFamily(
    Font(R.font.source_serif_4_regular, weight = FontWeight.Normal),
    Font(R.font.source_serif_4_semibold, weight = FontWeight.SemiBold),
    Font(R.font.source_serif_4_italic, weight = FontWeight.Normal, style = FontStyle.Italic),
)

val WurdaRunicFontFamily = FontFamily(
    Font(R.font.wurda_runes_regular, weight = FontWeight.Normal),
    Font(R.font.wurda_runes_bold, weight = FontWeight.Bold),
)

val WurdaNotoRunicFontFamily = FontFamily(
    Font(R.font.noto_sans_runic_regular, weight = FontWeight.Normal),
)

/**
 * Creates a platform [Typeface] using Wurda Runes first and falling back to Noto Sans Runic
 * on API 29+ for signs that Wurda Runes omits (such as U+16A5, U+16E8, U+16EE, U+16F0).
 */
fun createWurdaRunicTypeface(context: Context, weight: Int = 400): Typeface {
    val primaryRes = if (weight >= 600) R.font.wurda_runes_bold else R.font.wurda_runes_regular
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        val primaryFamily = PlatformFontFamily.Builder(
            PlatformFont.Builder(context.resources, primaryRes)
                .setWeight(if (weight >= 600) 700 else 400)
                .build(),
        ).build()
        val fallbackFamily = PlatformFontFamily.Builder(
            PlatformFont.Builder(context.resources, R.font.noto_sans_runic_regular)
                .setWeight(400)
                .build(),
        ).build()
        return Typeface.CustomFallbackBuilder(primaryFamily)
            .addCustomFallback(fallbackFamily)
            .build()
    }
    return context.resources.getFont(primaryRes)
}

/**
 * Compose [FontFamily] using Wurda Runes with Noto Sans Runic as custom fallback on API 29+.
 */
fun wurdaRunicFallbackFontFamily(context: Context, weight: Int = 400): FontFamily =
    FontFamily(createWurdaRunicTypeface(context, weight))

val WurdaGothicFontFamily = FontFamily(
    Font(R.font.noto_sans_gothic_regular, weight = FontWeight.Normal),
)

@Immutable
data class WurdaTextStyles(
    val headword: TextStyle = TextStyle(
        fontFamily = WurdaLemmaFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.headword.sp,
        lineHeight = (WurdaFontMetricsSp.headword * 1.05f).sp,
    ),
    val headwordCompact: TextStyle = TextStyle(
        fontFamily = WurdaLemmaFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.headwordCompact.sp,
        lineHeight = (WurdaFontMetricsSp.headwordCompact * 1.05f).sp,
    ),
    val title: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = WurdaFontMetricsSp.title.sp,
        lineHeight = (WurdaFontMetricsSp.title * 1.15f).sp,
    ),
    val heading: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.heading.sp,
        lineHeight = (WurdaFontMetricsSp.heading * 1.25f).sp,
    ),
    val lemmaList: TextStyle = TextStyle(
        fontFamily = WurdaLemmaFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.lemmaList.sp,
        lineHeight = (WurdaFontMetricsSp.lemmaList * 1.25f).sp,
    ),
    val lemmaForm: TextStyle = TextStyle(
        fontFamily = WurdaLemmaFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = WurdaFontMetricsSp.body.sp,
        lineHeight = (WurdaFontMetricsSp.body * 1.5f).sp,
    ),
    val body: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = WurdaFontMetricsSp.body.sp,
        lineHeight = (WurdaFontMetricsSp.body * 1.5f).sp,
    ),
    val small: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = WurdaFontMetricsSp.small.sp,
        lineHeight = (WurdaFontMetricsSp.small * 1.4f).sp,
    ),
    val label: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.label.sp,
        lineHeight = (WurdaFontMetricsSp.label * 1.4f).sp,
    ),
    val sectionHeading: TextStyle = TextStyle(
        fontFamily = WurdaUiFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = WurdaFontMetricsSp.sectionHeading.sp,
        lineHeight = (WurdaFontMetricsSp.sectionHeading * 1.3f).sp,
        letterSpacing = WurdaFontMetricsSp.sectionHeadingTrackingEm.em,
    ),
    val runePanel: TextStyle = TextStyle(
        fontFamily = WurdaRunicFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = WurdaFontMetricsSp.runePanel.sp,
        lineHeight = (WurdaFontMetricsSp.runePanel * 1.15f).sp,
        letterSpacing = WurdaFontMetricsSp.runePanelTrackingEm.em,
    ),
    val runePanelCompact: TextStyle = TextStyle(
        fontFamily = WurdaRunicFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = WurdaFontMetricsSp.runePanelCompact.sp,
        lineHeight = (WurdaFontMetricsSp.runePanelCompact * 1.15f).sp,
        letterSpacing = WurdaFontMetricsSp.runePanelTrackingEm.em,
    ),
) {
    fun runeInline(baseSizeSp: Float = WurdaFontMetricsSp.body): TextStyle = TextStyle(
        fontFamily = WurdaRunicFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = (baseSizeSp * WurdaFontMetricsSp.runeInlineScale).sp,
    )

    fun gothic(sizeSp: Float = WurdaFontMetricsSp.body): TextStyle = TextStyle(
        fontFamily = WurdaGothicFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = sizeSp.sp,
    )
}

val WurdaDefaultTextStyles = WurdaTextStyles()

val WurdaTypography = Typography(
    displayLarge = WurdaDefaultTextStyles.headword,
    displaySmall = WurdaDefaultTextStyles.headwordCompact,
    headlineMedium = WurdaDefaultTextStyles.title,
    titleLarge = WurdaDefaultTextStyles.heading,
    titleMedium = WurdaDefaultTextStyles.lemmaList,
    bodyLarge = WurdaDefaultTextStyles.body,
    bodyMedium = WurdaDefaultTextStyles.body,
    bodySmall = WurdaDefaultTextStyles.small,
    labelLarge = WurdaDefaultTextStyles.sectionHeading,
    labelMedium = WurdaDefaultTextStyles.label,
    labelSmall = WurdaDefaultTextStyles.small,
)

val LocalWurdaTextStyles = staticCompositionLocalOf { WurdaDefaultTextStyles }
