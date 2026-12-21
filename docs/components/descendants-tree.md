# DescendantsTree

Indented list of descendant language reflexes from a headword.

## Rules

- Language code sits in `color.text.muted`.
- Each term uses its own script font explicitly: **Noto Sans Gothic** for `got` and Gothic codepoints, **Noto Sans Runic** for Runic codepoints, and **Source Serif 4** for Latin forms.
- Hierarchy is communicated by indentation (`level * 16`).
- Terms remain selectable for copying.

## Tokens

- `color.text.muted`, `color.text.primary`
- `font.family.lemma`, `font.family.runic`, `font.family.gothic`, `space.4`

## Platform Mapping

- **Web:** `DescendantsTree` (`.desc-list`, `.desc-lang`, `.gothic`, `.runes`)
- **iOS:** `DescendantsTree(nodes:)`

## Screenshots

- Web (light / night): `../screenshots/web-entry-light.png`, `../screenshots/web-entry-night.png`
- iOS (light / night): `../screenshots/ios-descendants-tree-light.png`, `../screenshots/ios-descendants-tree-dark.png`

## Screenshots

| Platform | Light | Night |
| --- | --- | --- |
| iOS | ![iOS light](../screenshots/ios/ios-descendants-tree-light.png) | ![iOS night](../screenshots/ios/ios-descendants-tree-dark.png) |
| Web | ![Web light](../screenshots/web/entry-light.png) | ![Web night](../screenshots/web/entry-dark.png) |
