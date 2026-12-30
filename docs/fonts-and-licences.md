# Fonts and Licences

`Wurda Runes` is drawn in-house for Wurda under the MIT License. The four upstream font families are sourced from their official GitHub releases and stored unmodified with zero subsetting. None are loaded from a CDN.

| Family | Version / Origin | Upstream release / source | Licence |
| --- | --- | --- | --- |
| Wurda Runes | Regular (400) & Bold (700) bundled; Light source-only | `fonts/wurda-runes/` (`build.py`, `bindrunes.tsv`) | MIT License |
| Inter | `v4.1` | https://github.com/rsms/inter/releases/tag/v4.1 | SIL OFL 1.1 |
| Source Serif 4 | `4.005R` | https://github.com/adobe-fonts/source-serif/releases/tag/4.005R | SIL OFL 1.1 |
| Noto Sans Runic | `NotoSansRunic-v2.002` (fallback for unmapped runes) | https://github.com/notofonts/runic/releases/tag/NotoSansRunic-v2.002 | SIL OFL 1.1 |
| Noto Sans Gothic | `NotoSansGothic-v2.001` | https://github.com/notofonts/gothic/releases/tag/NotoSansGothic-v2.001 | SIL OFL 1.1 |

Exact release assets, lossless WOFF2 conversion commands for Noto Sans Runic and Noto Sans Gothic, and SHA-256 checksums for all files (including Wurda Runes) are recorded in [`../fonts/SOURCES.md`](../fonts/SOURCES.md).

Each OFL family keeps its own `OFL.txt` file next to the fonts under `fonts/<family>/`. Apps must ship [`../FONT-NOTICES.md`](../FONT-NOTICES.md) (or include its contents in their notices screen). The Swift package also bundles `FONT-NOTICES.md` inside `Sources/WurdaDesign/Resources/`.
