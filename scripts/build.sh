#!/bin/sh
# Build the site into $1 (default ./public) from a clean directory.
# Output must be byte-identical for the same commit; see repro-check.sh.
set -eu
out=${1:-public}
hugo=${HUGO:-hugo}
commit=${HUGO_SITE_COMMIT:-$(git rev-parse HEAD 2>/dev/null || echo unknown)}
rm -rf "$out"
HUGO_SITE_COMMIT="$commit" TZ=UTC "$hugo" build \
  --gc --minify --cleanDestinationDir \
  --environment production \
  --destination "$out" \
  --cacheDir "$(mktemp -d)" \
  --quiet
# House rules the CSP also enforces: no scripts, no inline styles, no
# third-party resources.
# Legal drafts carry "Review:" notes; a page that still has one is not
# ready to publish (drafts are excluded from the build until signed off).
if grep -rIl -e '<strong>Review:</strong>' "$out"; then
  echo "build.sh: a published page still contains a review note (files above)" >&2
  exit 1
fi
if grep -rIl -e '<script' -e ' style=' -e 'src="http' -e "src=http" "$out"; then
  echo "build.sh: script, inline style or remote resource found (files above)" >&2
  exit 1
fi
