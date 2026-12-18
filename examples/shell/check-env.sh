#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
	printf 'Usage: sh check-env.sh REQUIREMENTS ENV_FILE\n' >&2
	exit 2
fi

for file in "$@"; do
	if [ ! -f "$file" ] || [ ! -r "$file" ]; then
		printf 'Cannot read %s\n' "$file" >&2
		exit 2
	fi
done

awk '
	{ sub(/\r$/, "") }
	/^[[:space:]]*(#|$)/ { next }
	phase == "requirements" {
		if ($0 !~ /^[A-Z_][A-Z0-9_]*$/) {
			print "Invalid required variable name at line " FNR > "/dev/stderr"
			invalid = 1
		} else {
			required[++count] = $0
		}
		next
	}
	{
		equals = index($0, "=")
		if (!equals) next
		key = substr($0, 1, equals - 1)
		value = substr($0, equals + 1)
		if (value ~ /^[[:space:]]*(""|\047\047)?[[:space:]]*$/) delete configured[key]
		else configured[key] = 1
	}
	END {
		if (invalid || !count) exit 2
		for (i = 1; i <= count; i++) {
			if (!(required[i] in configured)) {
				print "Missing or empty: " required[i] > "/dev/stderr"
				missing = 1
			}
		}
		if (missing) exit 1
		print "All " count " required variables are set"
	}
' phase=requirements "$1" phase=config "$2"
