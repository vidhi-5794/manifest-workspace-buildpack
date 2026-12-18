#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
	printf 'Usage: sh check-release.sh OVERLAY\n' >&2
	exit 2
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
schema_source="https://raw.githubusercontent.com/yannh/kubernetes-json-schema/d1c4696e4196b30341bd6831f1eaead0585ce936"
schema_path='{{.NormalizedKubernetesVersion}}-standalone{{.StrictSuffix}}/{{.ResourceKind}}{{.KindSuffix}}.json'

kustomize build "$1" >"$work_dir/manifests.yaml"
kubeconform -strict -summary -kubernetes-version 1.35.0 \
	-schema-location "$schema_source/$schema_path" "$work_dir/manifests.yaml"
yq -o=json '.' "$work_dir/manifests.yaml" >"$work_dir/manifests.json"
jq -s -r -f release-policy.jq "$work_dir/manifests.json"
