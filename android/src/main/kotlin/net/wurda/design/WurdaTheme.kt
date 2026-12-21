package net.wurda.design

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.ReadOnlyComposable

@Composable
fun WurdaTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    val colors = if (darkTheme) WurdaDarkColors else WurdaLightColors
    val colorScheme = if (darkTheme) WurdaDarkColorScheme else WurdaLightColorScheme

    CompositionLocalProvider(
        LocalWurdaColors provides colors,
        LocalWurdaTextStyles provides WurdaDefaultTextStyles,
    ) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = WurdaTypography,
            content = content,
        )
    }
}

object WurdaTheme {
    val colors: WurdaColors
        @Composable
        @ReadOnlyComposable
        get() = LocalWurdaColors.current

    val textStyles: WurdaTextStyles
        @Composable
        @ReadOnlyComposable
        get() = LocalWurdaTextStyles.current
}
