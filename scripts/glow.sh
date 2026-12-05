#!/bin/sh
set -o errexit
REPO="charmbracelet/glow"
VERSION=$(curl -s "https://api.github.com/repos/${REPO}/releases/latest" | jq -r '.tag_name' | tr -d 'v')
ARCH="$(uname -m | sed 's/aarch64/arm64/')"
OS="$(uname -s)"
TARGET="glow_${VERSION}_${OS}_${ARCH}.tar.gz"
TMP="/tmp/glow"
mkdir -p "$TMP"
curl -sL "https://github.com/${REPO}/releases/download/v${VERSION}/${TARGET}" -o "${TMP}/${TARGET}"
sudo tar -xzf "${TMP}/${TARGET}" -C "$TMP" --strip-components=1 "glow_${VERSION}_${OS}_${ARCH}/glow"
sudo install "$TMP/glow" /usr/local/bin/
