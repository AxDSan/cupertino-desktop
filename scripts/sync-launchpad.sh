#!/bin/sh
# Refresh the vendored Launchpad plasmoid from its own repository.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
dest="$here/packages/plasma/plasmoids/org.cupertino.launchpad"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone --depth 1 https://github.com/AxDSan/cupertino-launchpad.git "$tmp/repo"
rm -rf "$dest"
cp -R "$tmp/repo/plasmoid" "$dest"
echo "launchpad refreshed: $(git -C "$tmp/repo" rev-parse --short HEAD)"
