# Interim brand

This is a placeholder until the designer's logo arrives. The look should stay calm, transparent and trustworthy: no padlocks, shields or neon.

## Mark

`static/img/mark.svg` (also used as `static/favicon.svg`) shows three linked nodes forming an "A". They stand for a chain of evidence: each record is linked to the one before it. The mark reads at 16 px.

**To swap in the final logo:** replace both SVG files and keep the same file names. If the new mark has its own background, remove the 32 px ink tile.

## Colours

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| Ink | `#0f2a3d` | `#0f2a3d` | Header, hero, footer |
| Signal teal | `#5fd3c3` | `#5fd3c3` | Accents on ink, primary button |
| Accent | `#0f766e` | `#5fd3c3` | Links and card rules on paper (5.4:1 on white) |
| Paper | `#fafaf7` | `#0b1620` | Page background |

## Type

Only system fonts are used (`system-ui`), because the CSP and the no-remote-resources rule mean no web fonts. The wordmark is set in HTML, at weight 800 with 0.14em letter-spacing.

## Rules the build enforces

There must be no scripts, no inline `style=` attributes and no remote resources. `scripts/build.sh` fails the build if any of these appear.
