#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo 'Usage: bash scripts/test-rebase.sh {release-gate|release-gate-sandbox|go|shell} [linux/arm64|linux/amd64]' >&2
  exit 2
fi

cd "$(dirname "$0")/.."
example=$1
platform=${2:-linux/arm64}
builder=heroku/builder:26
run_image=heroku/heroku:26
check_mode=1
case "$example" in
  release-gate|release-gate-sandbox)
    workspace=workspace
    check_mode=0
    ;;
  go) workspace=examples/go ;;
  shell)
    workspace=examples/shell
    builder=paketobuildpacks/builder-jammy-buildpackless-base:latest
    run_image=paketobuildpacks/run-jammy-base:latest
    ;;
  *)
    echo "Unknown rebase example: $example" >&2
    exit 2
    ;;
esac

metadata() {
  docker image inspect "$1" --format '{{index .Config.Labels "io.buildpacks.lifecycle.metadata"}}'
}
tool_digest() {
  jq -er '.buildpacks[] | select(.key == "examples/mise-sandbox-toolchain") | .layers.tools.sha'
}
require_tool_layer() {
  if ! docker image inspect "$1" --format '{{json .RootFS.Layers}}' |
    jq -e --arg digest "$2" 'index($digest) != null' >/dev/null; then
    echo "Tool layer $2 is missing from the filesystem of $1." >&2
    exit 1
  fi
}

if [[ "$example" == release-gate-sandbox ]]; then
  mkdir -p .generated
  scratch=$(mktemp -d "$PWD/.generated/sandbox-rebase.XXXXXXXX")
  source examples/release-gate/sandbox-test.sh
else
  scratch=$(mktemp -d)
fi
suffix=$(basename "$scratch" | tr '[:upper:]' '[:lower:]')
source_tag="cnb-rebase-source:$suffix"
run_tag="cnb-rebase-run:$suffix"
app_image="cnb-rebase-before:$suffix"
rebased="cnb-rebase-check:$suffix"
cleanup() {
  if [[ "$example" == release-gate-sandbox ]]; then
    cleanup_sandbox_test
  fi
  docker image rm "$rebased" "$app_image" "$run_tag" "$source_tag" >/dev/null 2>&1 || true
  rm -rf -- "$scratch"
}
trap cleanup EXIT
if [[ "$example" == release-gate-sandbox ]]; then
  prepare_sandbox_test
fi

if [[ $(docker image inspect "$run_image" --format '{{.Os}}/{{.Architecture}}' 2>/dev/null) != "$platform" ]]; then
  docker pull --platform "$platform" "$run_image"
fi
docker image tag "$run_image" "$source_tag"
docker image tag "$source_tag" "$run_tag"
# Build against the disposable tag so the lifecycle accepts a newer image at that same tag.
pack build "$app_image" --path "$workspace" --buildpack ./buildpack \
  --builder "$builder" --run-image "$run_tag" --platform "$platform" \
  --pull-policy if-not-present --env "MISE_BUILD_CHECK=$check_mode"

before=$(metadata "$app_image")
base_before=$(jq -er '.runImage.topLayer' <<<"$before")
tools_before=$(tool_digest <<<"$before")
require_tool_layer "$app_image" "$tools_before"

if [[ "$example" == release-gate-sandbox ]]; then
  run_sandbox_checkpoint "$app_image"
fi

mkdir "$scratch/base-context"
printf '%s\n' "$suffix" > "$scratch/base-context/rebase-marker"
chmod 0644 "$scratch/base-context/rebase-marker"
cat > "$scratch/base-context/Dockerfile" <<EOF
FROM $source_tag
COPY rebase-marker /etc/cnb-rebase-test-marker
EOF

docker build --platform "$platform" --pull=false --tag "$run_tag" "$scratch/base-context"
pack rebase "$rebased" --previous-image "$app_image" --run-image "$run_tag" --pull-policy never

after=$(metadata "$rebased")
base_after=$(jq -er '.runImage.topLayer' <<<"$after")
tools_after=$(tool_digest <<<"$after")
if [[ "$base_before" == "$base_after" ]]; then
  echo 'Expected the run-image base layer to change.' >&2
  exit 1
fi
if [[ "$tools_before" != "$tools_after" ]]; then
  echo 'Expected the buildpack tool layer to retain its exact digest.' >&2
  exit 1
fi
require_tool_layer "$rebased" "$tools_after"
marker=$(docker run --rm --entrypoint /bin/sh "$rebased" -ec 'cat /etc/cnb-rebase-test-marker')
if [[ "$marker" != "$suffix" ]]; then
  echo 'Expected to read the marker from the replacement run image.' >&2
  exit 1
fi
docker run --rm "$rebased"

if [[ "$example" == release-gate-sandbox ]]; then
  run_sandbox_resume "$rebased"
elif [[ "$example" == release-gate ]]; then
  gate=(docker run --rm -i --network none
    --entrypoint /layers/examples_mise-sandbox-toolchain/tools/bin/jq
    "$rebased" -r "$(<examples/release-gate/release-gate.jq)")
  ready=$("${gate[@]}" < examples/release-gate/release-checklist.json)
  blocked_code=0
  blocked=$("${gate[@]}" < examples/release-gate/release-checklist-blocked.json 2>&1) || blocked_code=$?
  if [[ "$ready" != 'Release ready' || "$blocked_code" != 1 ||
        "$blocked" != *'Artifact checksum: pending'* || "$blocked" != *'Staging smoke test: failed'* ]]; then
    echo 'Expected the rebased release gate to approve the ready fixture and report both blockers.' >&2
    exit 1
  fi
  printf '%s\n%s\n' "$ready" "$blocked"
fi

printf 'PASS %s\nBase changed: %s -> %s\nTool layer unchanged: %s\n' \
  "$example" "$base_before" "$base_after" "$tools_after"
