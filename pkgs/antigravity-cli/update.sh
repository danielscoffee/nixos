#!/usr/bin/env bash
# Pin manifest.json to the latest official Antigravity CLI release, ahead of
# nixpkgs. package.nix checks the binary tarball against the sha512 in it.
set -euo pipefail
cd "$(dirname "$0")"

base=https://storage.googleapis.com/antigravity-public/antigravity-cli
version=${1:-$(curl -fsSL "$base/latest")}
curl -fsSL "$base/$version/manifest.json" -o manifest.json
echo "antigravity-cli $version"
