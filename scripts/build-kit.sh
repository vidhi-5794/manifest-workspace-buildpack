#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
case "$(uname -m)" in
  arm64|aarch64) platform=linux/arm64 ;;
  x86_64) platform=linux/amd64 ;;
  *) echo 'This prototype supports ARM64 and x86-64 Linux images.' >&2; exit 1 ;;
esac

mkdir -p .generated
generated=$(mktemp -d "$PWD/.generated/build.XXXXXX")
kit_dir="$generated/cnb-tools"
mkdir "$kit_dir"
cp kit/cnb-tools.yaml "$kit_dir/"
image="cnb-mise-sandbox:$(basename "$generated")"

pack build "$image" \
  --path ./workspace \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform "$platform" \
  --pull-policy if-not-present --no-color >&2

container=$(docker create --platform "$platform" "$image")
trap 'docker rm "$container" >/dev/null 2>&1' EXIT
docker cp "$container:/layers/examples_mise-sandbox-toolchain/tools" "$kit_dir/toolchain" >&2
printf '%s\n' "$kit_dir"
