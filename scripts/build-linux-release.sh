#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

REPO="${GITHUB_REPO:-gscstart/deepseek-harness}"
ARTIFACTS="apps/desktop/.desktop-build/targets/linux-x64/unsigned-artifacts"

if [[ "${1:-}" == "--sync" ]]; then
  git fetch upstream
  git merge --no-edit upstream/master
  npm_config_registry="${npm_config_registry:-https://registry.npmmirror.com}" pnpm install
fi

export ELECTRON_MIRROR="${ELECTRON_MIRROR:-https://npmmirror.com/mirrors/electron/}"
export ELECTRON_BUILDER_BINARIES_MIRROR="${ELECTRON_BUILDER_BINARIES_MIRROR:-https://npmmirror.com/mirrors/electron-builder-binaries/}"
export DSH_RESOURCE_DOWNLOAD_TIMEOUT_MS="${DSH_RESOURCE_DOWNLOAD_TIMEOUT_MS:-600000}"

pnpm run package:desktop:linux:x64:local

version="$(node -p "require('./apps/desktop/package.json').version")"
tag="linux-v${version}"
notes="Linux x64 build of DeepSeek Harness ${version} (AppImage and .deb, unsigned)."

if gh release view "$tag" --repo "$REPO" >/dev/null 2>&1; then
  gh release upload "$tag" "$ARTIFACTS"/*.AppImage "$ARTIFACTS"/*.deb --repo "$REPO" --clobber
else
  gh release create "$tag" "$ARTIFACTS"/*.AppImage "$ARTIFACTS"/*.deb \
    --repo "$REPO" --title "DeepSeek Harness ${version} (Linux x64)" \
    --notes "$notes" --prerelease
fi
