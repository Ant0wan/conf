#!/bin/sh
set -o errexit
REPO="cli/cli"
VERSION=$(curl -s "https://api.github.com/repos/${REPO}/releases/latest" | jq -r '.tag_name' | tr -d 'v')
ARCH="$(uname -m | sed 's/x86_64/amd64/; s/aarch64/arm64/')"
OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
TARGET="gh_${VERSION}_${OS}_${ARCH}.tar.gz"
TMP="/tmp/gh"
mkdir -p "$TMP"
curl -sL "https://github.com/${REPO}/releases/download/v${VERSION}/${TARGET}" -o "${TMP}/${TARGET}"
sudo tar -xzf "${TMP}/${TARGET}" -C "$TMP" --strip-components=2 "gh_${VERSION}_${OS}_${ARCH}/bin/gh"
sudo install "$TMP/gh" /usr/local/bin/
# a failing extension must not abort the installation
set +o errexit
gh extension install github/gh-copilot
gh extension install nektos/act
echo "GitHub CLI has been successfully installed."
