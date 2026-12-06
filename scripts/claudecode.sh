#!/bin/bash
set -o errexit
if ! command -v claude >/dev/null 2>&1; then
	curl -fsSL https://claude.ai/install.sh | bash
fi

githubsource="https://raw.githubusercontent.com/Ant0wan/conf/main/claude"
mkdir -p "$HOME/.claude"
for f in CLAUDE.md settings.json; do
	if test -e "$HOME/.claude/$f"; then
		echo "$f already configured."
	elif test -e "$(dirname "$0")/../claude/$f"; then
		cp "$(dirname "$0")/../claude/$f" "$HOME/.claude/$f"
	else
		curl -fsSL "$githubsource/$f" -o "$HOME/.claude/$f"
	fi
done

if command -v ollama >/dev/null 2>&1; then
	ollama pull jaahas/crow:latest
	ollama launch claude --model jaahas/crow:latest
fi
