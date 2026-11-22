#!/usr/bin/env bash
# Pin manifest.zst.json to the latest official Claude Code release, ahead of
# nixpkgs. nixpkgs' claude-code takes the manifest as an argument and checks
# the binary against the checksums in it.
set -euo pipefail
cd "$(dirname "$0")"

base=https://downloads.claude.ai/claude-code-releases
version=${1:-$(curl -fsSL "$base/latest")}
curl -fsSL "$base/$version/manifest.zst.json" -o manifest.zst.json
echo "claude-code $version"
