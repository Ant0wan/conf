#!/bin/sh
set -o errexit
REPO="tldr-pages/tlrc"
VERSION=$(curl -s "https://api.github.com/repos/${REPO}/releases/latest" | jq -r '.tag_name')
ARCH="$(uname -m | sed 's/arm64/aarch64/')"
OS="$(uname -s | tr '[:upper:]' '[:lower:]' | sed 's/darwin/apple-darwin/; s/linux/unknown-linux-musl/')"
TARGET="tlrc-${VERSION}-${ARCH}-${OS}.tar.gz"
TMP="/tmp/tlrc"
mkdir -p "$TMP"
curl -sL "https://github.com/${REPO}/releases/download/${VERSION}/${TARGET}" -o "${TMP}/${TARGET}"
sudo tar -xzf "${TMP}/${TARGET}" -C "$TMP" tldr
sudo install "$TMP/tldr" /usr/local/bin/
