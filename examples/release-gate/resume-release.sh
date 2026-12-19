#!/bin/sh
set -eu

state=.release-resume
mkdir -p "$state"

if [ ! -f "$state/checkpoint" ]; then
	code=0
	jq -r -f release-gate.jq release-checklist-blocked.json >"$state/blocked.txt" 2>&1 || code=$?
	test "$code" -eq 1
	grep -Fq 'Artifact checksum: pending' "$state/blocked.txt"
	grep -Fq 'Staging smoke test: failed' "$state/blocked.txt"
	printf '%s\n' blocked-checked >"$state/checkpoint.tmp"
	mv "$state/checkpoint.tmp" "$state/checkpoint"
	printf '%s\n' 'Saved the blocked checklist result. Next step: check the ready fixture.'
	exit 0
fi

case "$(cat "$state/checkpoint")" in
	blocked-checked)
		test -s "$state/blocked.txt"
		jq -r -f release-gate.jq release-checklist.json >"$state/ready.txt"
		grep -Fxq 'Release ready' "$state/ready.txt"
		printf '%s\n' blocked-checked ready-checked >"$state/checkpoint.tmp"
		mv "$state/checkpoint.tmp" "$state/checkpoint"
		printf '%s\n' 'Resumed from the checkpoint. Release ready.'
		;;
	"$(printf '%s\n' blocked-checked ready-checked)")
		printf '%s\n' 'Both release checks are already complete.'
		;;
	*)
		printf '%s\n' 'Invalid release checkpoint.' >&2
		exit 1
		;;
esac
