#!/bin/sh
# Copy the risk register and control data from aiaiowe/grc into data/grc/.
#
# 1. Clone grc and resolve REF (default: main).
# 2. Require the pinned genesis to be an ancestor, no merge commits, and an
#    SSH signature from a key in trust/allowed_signers on every commit from
#    genesis to REF. A commit GitHub made, or an agent signed, fails.
# 3. Copy controls/*.yaml and risks/register.yaml, and write the commit ID to
#    static/.well-known/grc-commit.txt so the deployed site says what it shows.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
# shellcheck disable=SC1091
. "$here/grc.lock"
ref=${1:-main}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone -q "$GRC_REPO" "$tmp/grc"
cd "$tmp/grc"
[ "$(git rev-parse --show-object-format)" = sha256 ] || { echo "grc is not SHA-256" >&2; exit 1; }
head=$(git rev-parse -q --verify "origin/$ref^{commit}" || git rev-parse -q --verify "$ref^{commit}") \
  || { echo "cannot resolve $ref in grc" >&2; exit 1; }
git merge-base --is-ancestor "$GRC_GENESIS" "$head" || { echo "$head is not built on the pinned genesis" >&2; exit 1; }
[ -z "$(git rev-list --merges "$GRC_GENESIS..$head")" ] || { echo "merge commits found; main must be linear" >&2; exit 1; }

n=0
for c in $GRC_GENESIS $(git rev-list --reverse "$GRC_GENESIS..$head"); do
  git -c gpg.format=ssh -c gpg.ssh.program=ssh-keygen \
      -c gpg.ssh.allowedSignersFile="$root/trust/allowed_signers" \
      verify-commit "$c" >/dev/null 2>&1 || { echo "commit $c is not signed by a root key" >&2; exit 1; }
  n=$((n + 1))
done

out="$root/data/grc"
rm -rf "$out"
mkdir -p "$out" "$root/static/.well-known"
git show "$head:risks/register.yaml" > "$out/risks.yaml"
for f in meta evidence iso27001 nist80053 cyberessentials; do
  git show "$head:controls/$f.yaml" > "$out/$f.yaml"
done
echo "$head" > "$root/static/.well-known/grc-commit.txt"
printf 'commit: "%s"\ndate: %s\n' "$head" "$(git show -s --format=%cs "$head")" > "$out/source.yaml"
echo "grc: OK, $n signed commits from genesis to $(echo "$head" | cut -c1-12)"
