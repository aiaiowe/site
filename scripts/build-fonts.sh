#!/bin/sh
# Rebuild static/fonts/*.woff2 from the pinned Go fonts. Run by hand, and only
# when fonts.lock changes: the results are committed. Same pins, same bytes.
# Needs: go, and python3 with the pinned fonttools and brotli.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
# shellcheck disable=SC1091
. "$here/fonts.lock"
out=${1:-$here/../static/fonts}
python=${PYTHON:-python3}
mkdir -p "$out"
have=$("$python" -c 'from importlib.metadata import version as v; print(v("fonttools"), v("brotli"))')
if [ "$have" != "$FONTTOOLS_VERSION $BROTLI_VERSION" ]; then
  echo "build-fonts: need fonttools $FONTTOOLS_VERSION and brotli $BROTLI_VERSION, have $have" >&2
  exit 1
fi
info=$(go mod download -json "$GOFONT_MODULE@$GOFONT_VERSION")
field() { printf '%s\n' "$info" | sed -n "s/^[[:space:]]*\"$1\": \"\(.*\)\",\{0,1\}\$/\1/p"; }
if [ "$(field Sum)" != "$GOFONT_SUM" ]; then
  echo "build-fonts: module hash $(field Sum) is not the pinned $GOFONT_SUM" >&2
  exit 1
fi
src="$(field Dir)/font/gofont/ttfs"
# Latin, punctuation, arrows, maths and the box-drawing set.
range='U+0020-007E,U+00A0-017F,U+0192,U+02C6-02DD,U+2010-2044,U+20AC,U+2122,U+2190-21A8,U+2200-2265,U+2500-25CF'
for face in Regular Italic Medium Bold Mono Mono-Bold; do
  name=$(echo "go-$face" | tr '[:upper:]' '[:lower:]')
  "$python" -m fontTools.subset "$src/Go-$face.ttf" --unicodes="$range" \
    --flavor=woff2 --layout-features='*' --no-recalc-timestamp \
    --name-IDs='*' --notdef-outline --output-file="$out/$name.woff2"
done
sed -n '/^Copyright/,$p' "$src/README" > "$out/Go-fonts-LICENSE.txt"
