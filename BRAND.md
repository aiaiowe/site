# House style

Solarized, light and dark, set in the Go fonts. The look should stay calm, transparent and trustworthy: no padlocks, shields or neon. Structure comes from type, space and thin rules, not from boxes and shadows.

## Mark

`static/img/mark.svg` (also used as `static/favicon.svg`) shows three linked nodes forming an "A". They stand for a chain of evidence: each record is linked to the one before it. The mark reads at 16 px. It keeps its own ink (`#0f2a3d`) and teal (`#5fd3c3`).

### The sensor's mark

`static/img/sensor-mark.svg` is the same three linked nodes turned on their side to make a terminal prompt, with a cursor in amber (`#f0b429`). Use it for the sensor and the ways to install it. Use the company mark for everything else. Amber belongs to the cursor and appears in no other mark. This file is the only copy: other repositories link to `https://aiaiowe.uk/img/sensor-mark.svg`.

## Colours

[Solarized](https://ethanschoonover.com/solarized/), by Ethan Schoonover. The page follows the reader's system setting. Solarized's own text colours miss WCAG AA (4.5:1) on its own backgrounds: base00 on base3 is 4.1:1, and blue on base3 is 3.4:1. We keep its backgrounds and hues, and move the text colours along in lightness until they pass on both the page and the panel.

| Role | Light | Dark | Lowest contrast (light, dark) |
| --- | --- | --- | --- |
| Page | `#fdf6e3` base3 | `#002b36` base03 | |
| Panel | `#eee8d5` base2 | `#073642` base02 | |
| Headings | `#073642` base02 | `#eee8d5` base2 | 10.6, 10.6 |
| Text | `#2f464e` | `#bcc6c4` | 8.1, 7.4 |
| Muted text | `#4d626a` | `#a0adad` | 5.2, 5.6 |
| Links and main button | `#1c6aa3` | `#5fb0e8` | 4.7, 5.5 |
| Current page, status | `#17736c` | `#3fb8ae` | 4.6, 5.4 |

Terminal blocks are Solarized dark in both themes. They use the sensor's real colour codes, shown as a terminal with a Solarized palette shows them, with red lightened to pass AA.

## Type

Text is Go and code is Go Mono, by Bigelow & Holmes for the Go project. We serve our own copies from `static/fonts`, with the licence beside them. `scripts/build-fonts.sh` rebuilds them from the versions pinned in `scripts/fonts.lock`.

## Easter eggs

They are welcome if they work without scripts, are never in the way, and never touch a security claim. Nothing that looks like sensor output may be made up.

## Rules the build enforces

There must be no scripts, no inline `style=` attributes and no remote resources. `scripts/build.sh` fails the build if any of these appear.
