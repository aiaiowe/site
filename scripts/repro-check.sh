#!/bin/sh
# Build twice in separate clean directories and fail on any difference.
set -eu
a=$(mktemp -d); b=$(mktemp -d)
trap 'rm -rf "$a" "$b"' EXIT
"$(dirname "$0")/build.sh" "$a/public"
sleep 1   # different wall clock, same output
"$(dirname "$0")/build.sh" "$b/public"
if ! diff -r "$a/public" "$b/public" >/dev/null; then
  diff -r "$a/public" "$b/public" | head -40 >&2
  echo "repro-check: two builds of the same commit differ" >&2
  exit 1
fi
echo "repro-check: OK, $(find "$a/public" -type f | wc -l) files identical"
