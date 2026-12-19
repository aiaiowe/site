#!/bin/sh
# Write <dir>/.well-known/site-manifest.json: the commit, the Hugo version and
# the SHA-256 of every other file. Sorted, so the same input gives the same bytes.
set -eu
dir=${1:-public}
hugo=${HUGO:-hugo}
commit=${HUGO_SITE_COMMIT:-$(git rev-parse HEAD)}
mf="$dir/.well-known/site-manifest.json"
mkdir -p "$dir/.well-known"
rm -f "$mf" "$mf.sigstore.json"
{
  printf '{\n  "schema": "https://aiaiowe.uk/.well-known/site-manifest/v1",\n'
  printf '  "repository": "https://github.com/aiaiowe/site",\n'
  printf '  "commit": "%s",\n' "$commit"
  printf '  "hugo": "%s",\n' "$("$hugo" version | awk '{print $2}')"
  printf '  "files": {\n'
  (cd "$dir" && find . -type f ! -path './.well-known/site-manifest.json*' | sed 's|^\./||' | LC_ALL=C sort) |
  while IFS= read -r f; do
    printf '    "%s": "%s"\n' "$f" "$(sha256sum "$dir/$f" | cut -d' ' -f1)"
  done | sed '$!s/$/,/'
  printf '  }\n}\n'
} > "$mf"
echo "manifest: $(grep -c '": "[0-9a-f]\{64\}"' "$mf") files -> $mf"
