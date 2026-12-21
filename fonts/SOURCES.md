# Font Sources

All fonts in `wurda-design` are fetched directly from their upstream projects' official GitHub releases (never from a CDN) and committed unmodified with no subsetting. Each family's SIL Open Font License 1.1 file lives alongside its font files as `OFL.txt`.

## Inter

- **Version:** `v4.1`
- **Release:** https://github.com/rsms/inter/releases/tag/v4.1
- **Asset:** `Inter-4.1.zip`
- **Files used:**
  - `extras/ttf/Inter-Regular.ttf` -> `fonts/inter/Inter-Regular.ttf` (400)
  - `extras/ttf/Inter-Medium.ttf` -> `fonts/inter/Inter-Medium.ttf` (500)
  - `extras/ttf/Inter-SemiBold.ttf` -> `fonts/inter/Inter-SemiBold.ttf` (600)
  - `extras/ttf/Inter-Bold.ttf` -> `fonts/inter/Inter-Bold.ttf` (700)
  - `web/Inter-Regular.woff2` -> `fonts/inter/Inter-Regular.woff2` (400)
  - `web/Inter-Medium.woff2` -> `fonts/inter/Inter-Medium.woff2` (500)
  - `web/Inter-SemiBold.woff2` -> `fonts/inter/Inter-SemiBold.woff2` (600)
  - `web/Inter-Bold.woff2` -> `fonts/inter/Inter-Bold.woff2` (700)
  - `LICENSE.txt` -> `fonts/inter/OFL.txt`
- **Licence:** SIL Open Font License 1.1

## Source Serif 4

- **Version:** `4.005R`
- **Release:** https://github.com/adobe-fonts/source-serif/releases/tag/4.005R
- **Assets:** `source-serif-4.005_Desktop.zip`, `source-serif-4.005_WOFF2.zip`
- **Files used:**
  - `source-serif-4.005_Desktop/TTF/SourceSerif4-Regular.ttf` -> `fonts/source-serif-4/SourceSerif4-Regular.ttf` (400)
  - `source-serif-4.005_Desktop/TTF/SourceSerif4-Semibold.ttf` -> `fonts/source-serif-4/SourceSerif4-Semibold.ttf` (600)
  - `source-serif-4.005_Desktop/TTF/SourceSerif4-It.ttf` -> `fonts/source-serif-4/SourceSerif4-It.ttf` (400 italic)
  - `source-serif-4.005_WOFF2/TTF/SourceSerif4-Regular.ttf.woff2` -> `fonts/source-serif-4/SourceSerif4-Regular.woff2`
  - `source-serif-4.005_WOFF2/TTF/SourceSerif4-Semibold.ttf.woff2` -> `fonts/source-serif-4/SourceSerif4-Semibold.woff2`
  - `source-serif-4.005_WOFF2/TTF/SourceSerif4-It.ttf.woff2` -> `fonts/source-serif-4/SourceSerif4-It.woff2`
  - `source-serif-4.005_Desktop/LICENSE.md` -> `fonts/source-serif-4/OFL.txt`
- **Licence:** SIL Open Font License 1.1
- **Note on precomposed `ǫ` (`U+01EB`) and `ǭ` (`U+01ED`):** Adobe's official `Source Serif 4` `4.005R` release (static and variable) omits only these two characters from the full `2026.10.01-1` lexicon lemma and form export (`5,765` entries). Both decompose under Unicode NFD to `o` (`U+006F`), combining ogonek (`U+0328`), and combining macron (`U+0304`), all of which are present in Regular, Semibold, and Italic with GPOS mark-to-base anchor lookups on `o`. Wurda normalizes lemma and form display strings to NFD (via `normalizeLemmaForDisplay` on web and matching helpers on iOS and Android) so Source Serif 4 renders 100% of lexicon characters natively with no fallback font. `build/validate-tokens.mjs` enforces all 54 NFD codepoints against `Source Serif 4` (Regular, Semibold, Italic) and all 64 NFC codepoints against `Inter`, failing CI on any missing glyph.

## Noto Sans Runic

- **Version:** `NotoSansRunic-v2.002`
- **Release:** https://github.com/notofonts/runic/releases/tag/NotoSansRunic-v2.002
- **Asset:** `NotoSansRunic-v2.002.zip`
- **Files used:**
  - `NotoSansRunic/full/ttf/NotoSansRunic-Regular.ttf` -> `fonts/noto-sans-runic/NotoSansRunic-Regular.ttf` (400)
  - `../OFL.txt` -> `fonts/noto-sans-runic/OFL.txt`
- **WOFF2 conversion:** The upstream release ships TTF and OTF only. `NotoSansRunic-Regular.woff2` was produced losslessly (zero subsetting) using `fontTools`:
  `python -c 'from fontTools.ttLib import TTFont; f = TTFont("NotoSansRunic-Regular.ttf"); f.flavor = "woff2"; f.save("NotoSansRunic-Regular.woff2")'`
- **Licence:** SIL Open Font License 1.1

## Noto Sans Gothic

- **Version:** `NotoSansGothic-v2.001`
- **Release:** https://github.com/notofonts/gothic/releases/tag/NotoSansGothic-v2.001
- **Asset:** `NotoSansGothic-v2.001.zip`
- **Files used:**
  - `NotoSansGothic/full/ttf/NotoSansGothic-Regular.ttf` -> `fonts/noto-sans-gothic/NotoSansGothic-Regular.ttf` (400)
  - `../OFL.txt` -> `fonts/noto-sans-gothic/OFL.txt`
- **WOFF2 conversion:** The upstream release ships TTF and OTF only. `NotoSansGothic-Regular.woff2` was produced losslessly (zero subsetting) using `fontTools`:
  `python -c 'from fontTools.ttLib import TTFont; f = TTFont("NotoSansGothic-Regular.ttf"); f.flavor = "woff2"; f.save("NotoSansGothic-Regular.woff2")'`
- **Licence:** SIL Open Font License 1.1

## SHA-256 Checksums

```text
288316099b1e0a47a4716d159098005eef7c0066921f34e3200393dbdb01947f  fonts/inter/Inter-Bold.ttf
97ad806f526e41546d46365bb3a393145f75b7b1568913db74549ad8b8dba872  fonts/inter/Inter-Medium.ttf
40d692fce188e4471e2b3cba937be967878f631ad3ebbbdcd587687c7ebe0c82  fonts/inter/Inter-Regular.ttf
78a843fade9d4612a5567302fb595b56976eb5fcebf4fea5a5912d638bafcde3  fonts/inter/Inter-SemiBold.ttf
fa888127b6da015b65569f0351f3b5c391ad928904951f1c20e9f8462a8d95ea  fonts/inter/Inter-Bold.woff2
0ff3e94614e1493eb556314fd247ae6c4a85a7783b4cc86be539940cf83f2a48  fonts/inter/Inter-Medium.woff2
e06f6b1bc553aaea4e4668023ed0ab0a147129c3107f511bc7d03d361b0ae085  fonts/inter/Inter-Regular.woff2
5cb7103e4e605989afebc03d989c79201e54b21b5183db33981f70db9178a301  fonts/inter/Inter-SemiBold.woff2
262481e844521b326f5ecd053e59b98c8b2da78c8ee1bdbb6e8174305e54935a  fonts/inter/OFL.txt
1977c6f245a6f1ae4b421370b0aba480238cc8a31744b7e3ef7f92569f662c07  fonts/noto-sans-gothic/NotoSansGothic-Regular.ttf
563a0789c2fe76c61910b59b7699eb1d117dbb94d3f2adfe4424c73786e877f3  fonts/noto-sans-gothic/NotoSansGothic-Regular.woff2
f7107137477d250fc49410833110c25ffd8b96a78b1a25e1f1b967e876070949  fonts/noto-sans-gothic/OFL.txt
a2591d6895cef6b5a19a5e73f452322260d9fca8eecb6022ab8a0734e2624a02  fonts/noto-sans-runic/NotoSansRunic-Regular.ttf
61727b782d48e9dfcf97acbfdefb7529fe84615147e61e7d99aebcf9c7f80b6d  fonts/noto-sans-runic/NotoSansRunic-Regular.woff2
b0fbcb9eaf0f5f415358bfefa5999ee75e18cde4a275b78285b2140a9e381865  fonts/noto-sans-runic/OFL.txt
9d2950a8f1da66e21502c35d646a1d2148e79f9ea43fd2158cf02f5232e7f430  fonts/source-serif-4/SourceSerif4-It.ttf
e5a4ee6a3d87bb9024796be390c6771e2a0eb1883dae25effaf57ca01668e24b  fonts/source-serif-4/SourceSerif4-Regular.ttf
36db62940cb5728b12b1802476dc7fcf4c6c519a7bdd476ba23a4e555fc4655f  fonts/source-serif-4/SourceSerif4-Semibold.ttf
ca3b17ed1e3e668ffd9e03385cfd46e1b095df783de53710d25d41241496026b  fonts/source-serif-4/SourceSerif4-It.woff2
6b053e98f0838afe81f3e784727be4583a7c13bb42f198dc5202ecffee0aaee0  fonts/source-serif-4/SourceSerif4-Regular.woff2
457a13ac92e977d82e376038a2daac7fdb5433610910bf5787bdf6c1c3781865  fonts/source-serif-4/SourceSerif4-Semibold.woff2
75784a295293a8992f5a8d99210566e0064a012e6dab6731305e3787f15896c7  fonts/source-serif-4/OFL.txt
```
