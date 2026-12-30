# DescendantsTree

Collapsible tree of descendant language reflexes from a headword, with branch lines, full language names, and optional Wiktionary Latin spellings.

## Rules

- Shows the full language name (`languageName`, falling back to `languageCode`) in `color.text.muted`.
- Each term uses its own script font explicitly: **Noto Sans Gothic** for `got` and Gothic codepoints, **Wurda Runes** (falling back to **Noto Sans Runic**) for Runic codepoints, and **Source Serif 4** for Latin forms.
- Terms in right-to-left scripts (Hebrew, Arabic, Syriac) are isolated with Unicode FSI/PDI marks (`\u{2068}...\u{2069}`) inside LTR rows so surrounding Latin text is not reordered.
- When a term carries a Latin spelling (`roman`) from Wiktionary, it renders directly after the term in `color.text.muted`. Never fabricate or transliterate spellings at runtime.
- Branch lines (`color.border`) connect children under each expanded parent.
- When `collapsible` is `true`, parent nodes render an accent disclosure chevron with a minimum 44 pt tap target.
- `maxDepth` limits rendered nesting depth for compact previews (for example `maxDepth: 2, collapsible: false` on a word page).
- Terms remain selectable for copying on iOS and macOS (text selection is omitted on watchOS).
- VoiceOver reads the full language name, each term with its Latin spelling when present, the nesting level (`level N`), and whether a collapsible branch is `open` or `closed`.

## Tokens

- `color.text.muted`, `color.text.primary`, `color.border`, `color.accent`
- `font.family.lemma`, `font.family.runic`, `font.family.gothic`, `space.4`

## Platform Mapping

- **Web:** `DescendantsTree` (`.desc-list`, `.desc-lang`, `.gothic`, `.runes`)
- **iOS:** `DescendantsTree(nodes:maxDepth:collapsible:initiallyExpanded:)`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-descendants-tree-light.png) | ![iOS night](../screenshots/ios/ios-descendants-tree-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
