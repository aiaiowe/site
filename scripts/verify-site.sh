#!/bin/sh
# Check that the live site is exactly what the deploy workflow built and signed.
#
#   scripts/verify-site.sh [https://aiaiowe.uk]
#
# Needs: curl, sha256sum (or shasum -a 256), cosign v2+.
# Exit codes: 0 verified, 1 verification failed, 2 a tool is missing.
# 1. Verifies the manifest's Sigstore signature: it must come from this
#    repository's deploy workflow on main, and be logged in Rekor.
# 2. Fetches every file listed in the manifest and compares its SHA-256.
# 3. Prints the commit the site was built from, so you can rebuild it yourself
#    (scripts/build.sh) and compare.
set -eu
base=${1:-https://aiaiowe.uk}
base=${base%/}
identity='https://github.com/aiaiowe/site/.github/workflows/deploy.yml@refs/heads/main'
issuer='https://token.actions.githubusercontent.com'

if command -v sha256sum >/dev/null; then sha() { sha256sum | cut -d' ' -f1; }
else sha() { shasum -a 256 | cut -d' ' -f1; }; fi

for tool in curl cosign; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "SKIPPED: $tool is not installed, so nothing was checked." >&2
    echo "Install cosign v2 or later: https://docs.sigstore.dev/cosign/system_config/installation/" >&2
    exit 2
  fi
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
get() { curl -sSf --proto '=https' --tlsv1.2 "$@"; }

get -o "$tmp/m.json" "$base/.well-known/site-manifest.json"
get -o "$tmp/m.bundle" "$base/.well-known/site-manifest.json.sigstore.json"

if ! cosign verify-blob --bundle "$tmp/m.bundle" \
  --certificate-identity "$identity" --certificate-oidc-issuer "$issuer" \
  "$tmp/m.json" >"$tmp/cosign.log" 2>&1; then
  cat "$tmp/cosign.log" >&2
  echo "FAIL: manifest signature does not verify (cosign output above)" >&2
  exit 1
fi
echo "signature: OK ($identity)"

commit=$(sed -n 's/^  "commit": "\([0-9a-f]*\)",$/\1/p' "$tmp/m.json")
echo "commit:    $commit"

fail=0; n=0
sed -n 's/^    "\([^"]*\)": "\([0-9a-f]\{64\}\)",\{0,1\}$/\1 \2/p' "$tmp/m.json" > "$tmp/list"
while read -r path want; do
  case "$path" in
    index.html) url="$base/" ;;
    */index.html) url="$base/${path%index.html}" ;;
    *) url="$base/$path" ;;
  esac
  got=$(get "$url" | sha) || got=fetch-error
  n=$((n + 1))
  if [ "$got" != "$want" ]; then
    echo "MISMATCH: $path ($url)" >&2
    fail=$((fail + 1))
  fi
done < "$tmp/list"

if [ "$fail" -ne 0 ]; then
  echo "FAIL: $fail of $n files differ from the signed manifest" >&2
  exit 1
fi
echo "files:     OK, $n of $n match the signed manifest"
