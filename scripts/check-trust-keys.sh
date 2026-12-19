#!/bin/sh
# Check that this repository's trust/ keys match the signed key set in the
# AIAIOWE trust repository.
#
# 1. Clone aiaiowe/trust and check that TRUST_TAG points at the pinned genesis
#    commit or a descendant of it.
# 2. Check the tag's signature against the root keys in the trust repo as of
#    the genesis commit (pinned, so the tag cannot vouch for itself).
# 3. Compare key lines (principal, options, key; comments ignored):
#    trust/allowed_signers  == trust repo trust/allowed_signers
#    trust/agent_signers    == trust repo products/agent_signers
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
# shellcheck disable=SC1091
. "$here/trust.lock"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone -q "$TRUST_REPO" "$tmp/trust"
cd "$tmp/trust"
[ "$(git rev-parse --show-object-format)" = sha256 ] || { echo "trust repo is not SHA-256" >&2; exit 1; }
git cat-file -e "$TRUST_GENESIS^{commit}" || { echo "pinned genesis $TRUST_GENESIS not found" >&2; exit 1; }
target=$(git rev-parse "$TRUST_TAG^{commit}")
git merge-base --is-ancestor "$TRUST_GENESIS" "$target" || { echo "$TRUST_TAG is not built on the pinned genesis" >&2; exit 1; }

git show "$TRUST_GENESIS:trust/allowed_signers" > "$tmp/root_signers"
git -c gpg.format=ssh -c gpg.ssh.program=ssh-keygen -c gpg.ssh.allowedSignersFile="$tmp/root_signers" tag -v "$TRUST_TAG" >/dev/null 2>&1 \
  || { echo "$TRUST_TAG signature does not verify against the genesis root keys" >&2; exit 1; }

keys() { grep -v '^[[:space:]]*#' "$1" | grep -v '^[[:space:]]*$' | awk '{print $1, $2, $3, $4}' | LC_ALL=C sort; }
git show "$target:trust/allowed_signers" > "$tmp/want_allowed"
git show "$target:products/agent_signers" > "$tmp/want_agent"
fail=0
keys "$tmp/want_allowed" > "$tmp/a1"; keys "$root/trust/allowed_signers" > "$tmp/a2"
keys "$tmp/want_agent" > "$tmp/b1"; keys "$root/trust/agent_signers" > "$tmp/b2"
cmp -s "$tmp/a1" "$tmp/a2" || { echo "trust/allowed_signers differs from $TRUST_TAG:" >&2; diff "$tmp/a1" "$tmp/a2" >&2 || true; fail=1; }
cmp -s "$tmp/b1" "$tmp/b2" || { echo "trust/agent_signers differs from $TRUST_TAG products/agent_signers:" >&2; diff "$tmp/b1" "$tmp/b2" >&2 || true; fail=1; }
[ "$fail" -eq 0 ] || exit 1
echo "trust keys: OK, match $TRUST_TAG ($(git rev-parse --short=12 "$target")) signed by a genesis root key"
