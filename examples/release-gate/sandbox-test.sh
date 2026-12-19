# Sourced by scripts/test-rebase.sh for the release-gate-sandbox case.

prepare_sandbox_test() {
  release_dir=examples/release-gate
  sandbox_workspace="$scratch/workspace"
  sandbox_prefix="cnb-resume-${suffix//./-}"
  sandbox_control="$sandbox_prefix-control"
  sandbox_before="$sandbox_prefix-before"
  sandbox_after="$sandbox_prefix-after"
  sandbox_before_image="${sandbox_prefix}:before"
  sandbox_after_image="${sandbox_prefix}:after"

  allowed_host=$(jq -er '.allowed_host | select(test("^[a-z0-9.-]+$"))' "$release_dir/sandbox-policy.json")
  denied_host=$(jq -er '.denied_host | select(test("^[a-z0-9.-]+$"))' "$release_dir/sandbox-policy.json")
  if [[ "$allowed_host" == "$denied_host" ]]; then
    echo 'The policy probes need two different hosts.' >&2
    return 1
  fi

  mkdir "$sandbox_workspace" "$scratch/workload-context"
  cp "$release_dir"/release-{gate.jq,checklist.json,checklist-blocked.json} \
    "$release_dir/resume-release.sh" "$sandbox_workspace/"
}

cleanup_sandbox_test() {
  local name image
  for name in "$sandbox_control" "$sandbox_before" "$sandbox_after"; do
    sbx --no-input rm --force "$name" >/dev/null 2>&1 || true
  done
  for image in "$sandbox_before_image" "$sandbox_after_image"; do
    sbx --no-input template rm --force "$image" >/dev/null 2>&1 || true
  done
  docker image rm "$sandbox_before_image" "$sandbox_after_image" >/dev/null 2>&1 || true
}

load_sandbox_template() {
  local parent=$1 template=$2 parent_layers
  local archive="$scratch/template.tar"
  docker build --platform "$platform" --pull=false \
    --build-arg "WORKSPACE_IMAGE=$parent" \
    -f "$release_dir/sandbox.Dockerfile" -t "$template" "$scratch/workload-context"
  parent_layers=$(docker image inspect "$parent" --format '{{json .RootFS.Layers}}')
  docker image inspect "$template" --format '{{json .RootFS.Layers}}' |
    jq -e --argjson parent "$parent_layers" '.[0:($parent | length)] == $parent' >/dev/null
  docker image save -o "$archive" "$template"
  sbx --no-input template load "$archive"
  rm -f -- "$archive"
}

start_sandbox() {
  local name=$1 template=$2
  shift 2
  sbx --no-input create --name "$name" --pull never --template "$template" \
    --cpus 2 --memory 2g --skills off --static-mcp none "$@" shell "$sandbox_workspace"
}

probe_host() {
  sbx --no-input exec "$1" curl --silent --show-error --max-time 15 \
    --output /dev/null --write-out '%{http_code} %{http_connect}' "https://$2/"
}

verify_sandbox_policy() {
  local name=$1 allowed denied
  allowed=$(probe_host "$name" "$allowed_host")
  denied=$(probe_host "$name" "$denied_host") || true
  if [[ ! "${allowed%% *}" =~ ^[23][0-9]{2}$ || " $denied " != *' 403 '* ]]; then
    printf 'Expected %s to be reachable and %s to be denied. Saw %s and %s.\n' \
      "$allowed_host" "$denied_host" "$allowed" "$denied" >&2
    return 1
  fi
  printf 'Policy enforced in %s: %s reachable, %s denied.\n' "$name" "$allowed_host" "$denied_host"
}

run_sandbox_checkpoint() {
  load_sandbox_template "$1" "$sandbox_before_image"
  start_sandbox "$sandbox_control" "$sandbox_before_image"
  local control
  control=$(probe_host "$sandbox_control" "$denied_host")
  if [[ ! "${control%% *}" =~ ^[23][0-9]{2}$ ]]; then
    printf 'The deny probe must be reachable under the existing policy for this test. Saw %s.\n' "$control" >&2
    return 1
  fi
  sbx --no-input rm --force "$sandbox_control"

  start_sandbox "$sandbox_before" "$sandbox_before_image" --deny-network "$denied_host:443"
  verify_sandbox_policy "$sandbox_before"
  sbx --no-input exec "$sandbox_before" /bin/sh -ec \
    'test ! -e /etc/cnb-rebase-test-marker; sh resume-release.sh'
  grep -Fxq blocked-checked "$sandbox_workspace/.release-resume/checkpoint"
  test ! -e "$sandbox_workspace/.release-resume/ready.txt"
  cp "$sandbox_workspace/.release-resume/blocked.txt" "$scratch/blocked-before.txt"
  sbx --no-input stop "$sandbox_before"
}

run_sandbox_resume() {
  load_sandbox_template "$1" "$sandbox_after_image"
  start_sandbox "$sandbox_after" "$sandbox_after_image" --deny-network "$denied_host:443"
  verify_sandbox_policy "$sandbox_after"
  local marker
  marker=$(sbx --no-input exec "$sandbox_after" cat /etc/cnb-rebase-test-marker)
  test "$marker" = "$suffix"
  sbx --no-input exec "$sandbox_after" /bin/sh -ec \
    'grep -Fxq blocked-checked .release-resume/checkpoint; sh resume-release.sh'
  cmp "$scratch/blocked-before.txt" "$sandbox_workspace/.release-resume/blocked.txt"
  grep -Fxq 'Release ready' "$sandbox_workspace/.release-resume/ready.txt"
  test "$(cat "$sandbox_workspace/.release-resume/checkpoint")" = "$(printf '%s\n' blocked-checked ready-checked)"
  printf '%s\n' 'PASS sandbox: replacement base visible, saved report retained, release check resumed, deny policy enforced.'
}
