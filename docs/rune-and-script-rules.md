# Rune and Script Rules

## Wurda Runes First

Use **Wurda Runes** first for runic text (`U+16A0` to `U+16FF`), with **Noto Sans Runic** kept as the immediate fallback for any sign that Wurda Runes lacks (for example `ᚥ` `U+16A5`, `ᛨ`, `ᛮ`, `ᛰ`). Preserve `U+200D` (zero width joiner) and the `GSUB` `ccmp` bindrune feature when bundling or copying the font. Never rely on system fallback fonts for runes or Gothic. Staveless runes may override the face with a caller-supplied font name (BabelStone Runic Staveless).

## Always Show Transliteration and Script Name

Every component or screen that displays runes must also show:

1. The transliteration next to or directly below the runes.
2. The script name (for example, Elder Futhark or Younger Futhark).
3. The attestation status label (`attested` or `reconstructed`) in words.

## Rune Panels

Large runic spellings appear inside the dark ink rune panel (`color.rune-panel.bg`) in both light and night themes, with:

- Runes in `color.rune-panel.fg` (`#F6F4EF`), tracked at `0.06em`.
- Transliteration and script name in `color.rune-panel.meta` (`#CFC8BB`).
- Links and actions in `color.rune-panel.link` (`#F0B8A8`).

## Gothic Text

Gothic forms (`got`, Unicode block `U+10330` to `U+1034F`) always set **Noto Sans Gothic** explicitly. On iOS, use `.wurdaGothicFont()`. On Android, use `WurdaTheme.textStyles.gothic()`. On web, use `var(--wurda-font-family-gothic)`.

## Latin Extended and Combining Marks

Lemmas and inflected forms use **Source Serif 4** with zero subsetting.

- Confirmed present in Source Serif 4 `4.005R`: `ą`, `ō`, `ū`, `þ`, `ð`, combining circumflex (`U+0302`), and combining ogonek (`U+0328`) with GPOS mark-to-base anchor lookups attached to `o`.
- Known upstream limitation: Adobe's official `Source Serif 4` `4.005R` release (static and variable) omits precomposed `U+01EB` (`ǫ`) and `U+01ED` (`ǭ`). Decomposed NFD (`o` + `U+0328`, `o` + `U+0328` + `U+0304`, and `o` + `U+0328` + `U+0302`) renders natively in all three Source Serif 4 faces with zero fallback. Every platform package exposes a display normalization helper:
  - Web: `normalizeLemmaForDisplay(text)` from `@wurda/design`
  - Swift: `WurdaTypography.lemmaDisplayString(_:)` from `WurdaDesign`
  - Android: `normalizeLemmaForDisplay(text)` from `net.wurda.design`
