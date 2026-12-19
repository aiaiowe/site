#!/bin/sh
# Install the pinned Hugo into $1 (default ./bin) and refuse a wrong hash.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
# shellcheck disable=SC1091
. "$here/hugo.lock"
dest=${1:-bin}
mkdir -p "$dest"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
url="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-amd64.tar.gz"
curl -sSfL --proto '=https' -o "$tmp/hugo.tgz" "$url"
echo "${HUGO_SHA256_LINUX_AMD64}  $tmp/hugo.tgz" | sha256sum -c -
tar -xzf "$tmp/hugo.tgz" -C "$tmp" hugo
install -m 0755 "$tmp/hugo" "$dest/hugo"
"$dest/hugo" version
