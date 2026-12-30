# Design Principles

Wurda keeps the runestone look approved for `wurda-web` across web, iOS, and Android, with both light and night themes following the reader's system setting.

## 1. Honest Labels

Every word and every rune spelling carries its status label: **attested** (green) or **reconstructed** (ochre). The label always shows the word, never colour alone. Reconstructed headwords also keep their leading asterisk.

## 2. Runes Always Have Context

Runes are never shown without their transliteration and script name nearby. Large display runes always sit on the dark ink rune panel in both light and night themes.

## 3. Explicit Script Fonts

Platforms do not guarantee built-in runic or Gothic fonts. Every platform bundles **Wurda Runes** (MIT) and the four SIL OFL fonts locally and sets **Wurda Runes** (with **Noto Sans Runic** fallback) and **Noto Sans Gothic** explicitly on those spans.

## 4. Accessible by Default

- Every text colour pair passes WCAG 2.1 **4.5:1** contrast in both light and night themes. CI fails if any pair drops below `4.5:1`.
- Text scales with the reader's setting: `rem` on web, Dynamic Type on iOS, and `sp` on Android.
- Interactive touch targets are at least **44 pt** tall (44 dp on Android, 44 px on web).
- Keyboard focus rings use `color.focus` (`color.accent`) and remain visible in both themes.

## 5. Native Platform Controls

Phones use native SwiftUI and Jetpack Compose controls themed by Wurda tokens. Icons come from SF Symbols on iOS and Material Symbols on Android. Do not redraw standard system controls.
