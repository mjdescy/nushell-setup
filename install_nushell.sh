#!/bin/sh

brew install nushell

if ! command -v nu >/dev/null 2>&1; then
	echo "Error: Nushell install failed (nu command not found)." >&2
	exit 1
fi
