#!/bin/sh
set -eu

for tool in "$@"; do
	if command -v "$tool" >/dev/null 2>&1; then
		printf '%s is on PATH\n' "$tool"
	else
		printf '%s is missing\n' "$tool" >&2
		exit 1
	fi
done
