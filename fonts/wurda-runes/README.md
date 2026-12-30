# Wurda Runes

Rune typeface drawn from scratch for Wurda, with proportions following the short Gallehus horn (DR 12). No Noto or external outlines are included.

## Files

- `WurdaRunes-Light.ttf` / `WurdaRunes-Light.woff2` (source weight, not bundled by default; legacy family name `Wurda Runes Light`)
- `WurdaRunes-Regular.ttf` / `WurdaRunes-Regular.woff2` (weight 400, family `Wurda Runes`)
- `WurdaRunes-Bold.ttf` / `WurdaRunes-Bold.woff2` (weight 700, family `Wurda Runes`)
- `build.py`: builds the font outlines from scratch
- `bindrunes.tsv`: list of inscriptions whose shapes the bindrune rules follow

## Coverage and Bindrunes

- 70 runic signs covering Elder Futhark, Younger Futhark (long-branch and short-twig), Anglo-Frisian Futhorc, Medieval Runes, keyboard long-press forms, and the word dividers (`᛫`, `᛬`, `᛭`), plus space (`U+0020`).
- No Latin letters and no ASCII/general punctuation.
- 115 bindrunes (two or three runes on one stave) joined via the OpenType `GSUB` `ccmp` feature when runes are separated by `U+200D` (zero width joiner). Keep `U+200D` and `GSUB` `ccmp` intact when copying or packaging the font.
- Metrics match Noto Sans Runic: cap/rune height `714`, line box `1069 / -293` (em `1000`).

## Building

Requires Python with `fonttools`, `brotli`, and `shapely`:

```sh
python build.py DRAFTDIR [RELEASEDIR]
```

## Sources

Historical shape references for individual runes are noted on each line of `build.py`. Bindrune references are listed in `bindrunes.tsv`.

## Licence

MIT License — Copyright (c) Wurda contributors. See [`../../LICENSE`](../../LICENSE).
