package net.wurda.design

import android.content.Context
import androidx.compose.ui.graphics.Color
import androidx.test.core.app.ApplicationProvider
import net.wurda.design.generated.WurdaDarkColorHex
import net.wurda.design.generated.WurdaLightColorHex
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class WurdaThemeTest {
    @Test
    fun allColorTokensExistInLightAndDarkSchemes() {
        val lightMap = WurdaLightColors.asMap()
        val darkMap = WurdaDarkColors.asMap()

        assertEquals(WurdaLightColorHex.all.keys, lightMap.keys)
        assertEquals(WurdaDarkColorHex.all.keys, darkMap.keys)
        assertEquals(23, lightMap.size)

        for ((token, hex) in WurdaLightColorHex.all) {
            assertEquals("Light mismatch for $token", Color(hex), lightMap[token])
        }
        for ((token, hex) in WurdaDarkColorHex.all) {
            assertEquals("Dark mismatch for $token", Color(hex), darkMap[token])
        }
    }

    @Test
    fun material3ColorSchemesMapWurdaRoles() {
        assertEquals(WurdaLightColors.accent, WurdaLightColorScheme.primary)
        assertEquals(WurdaLightColors.onAccent, WurdaLightColorScheme.onPrimary)
        assertEquals(WurdaLightColors.bgPage, WurdaLightColorScheme.background)
        assertEquals(WurdaLightColors.bgCard, WurdaLightColorScheme.surface)
        assertEquals(WurdaLightColors.bgSurface, WurdaLightColorScheme.surfaceVariant)
        assertEquals(WurdaLightColors.textPrimary, WurdaLightColorScheme.onBackground)
        assertEquals(WurdaLightColors.border, WurdaLightColorScheme.outline)

        assertEquals(WurdaDarkColors.accent, WurdaDarkColorScheme.primary)
        assertEquals(WurdaDarkColors.onAccent, WurdaDarkColorScheme.onPrimary)
        assertEquals(WurdaDarkColors.bgPage, WurdaDarkColorScheme.background)
        assertEquals(WurdaDarkColors.bgCard, WurdaDarkColorScheme.surface)
        assertEquals(WurdaDarkColors.bgSurface, WurdaDarkColorScheme.surfaceVariant)
        assertEquals(WurdaDarkColors.textPrimary, WurdaDarkColorScheme.onBackground)
        assertEquals(WurdaDarkColors.border, WurdaDarkColorScheme.outline)
    }

    @Test
    fun bundledFontResourcesOpenAndConstructFamilies() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        val fontIds = listOf(
            R.font.inter_regular,
            R.font.inter_medium,
            R.font.inter_semibold,
            R.font.inter_bold,
            R.font.source_serif_4_regular,
            R.font.source_serif_4_semibold,
            R.font.source_serif_4_italic,
            R.font.wurda_runes_regular,
            R.font.wurda_runes_bold,
            R.font.noto_sans_runic_regular,
            R.font.noto_sans_gothic_regular,
        )

        for (resId in fontIds) {
            context.resources.openRawResource(resId).use { stream ->
                val header = ByteArray(4)
                val read = stream.read(header)
                assertEquals("Expected TTF header bytes for $resId", 4, read)
                assertTrue("Font stream should not be empty for $resId", stream.available() > 0)
            }
        }

        assertNotNull(WurdaUiFontFamily)
        assertNotNull(WurdaLemmaFontFamily)
        assertNotNull(WurdaRunicFontFamily)
        assertNotNull(WurdaNotoRunicFontFamily)
        assertNotNull(WurdaGothicFontFamily)
        assertEquals(WurdaRunicFontFamily, WurdaDefaultTextStyles.runePanel.fontFamily)
        assertNotNull(createWurdaRunicTypeface(context, 400))
        assertNotNull(createWurdaRunicTypeface(context, 700))
        assertNotNull(wurdaRunicFallbackFontFamily(context))
        assertEquals(WurdaGothicFontFamily, WurdaDefaultTextStyles.gothic().fontFamily)
        assertEquals(WurdaLemmaFontFamily, WurdaDefaultTextStyles.headword.fontFamily)
        assertEquals("o\u0328\u0304", normalizeLemmaForDisplay("\u01ED"))
        assertEquals("o\u0328", normalizeLemmaForDisplay("\u01EB"))
    }
}
