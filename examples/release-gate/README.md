# Release gate with Node.js and jq

Before promoting a release, a developer needs to know whether the tests, artifact checks, and staging smoke test passed. The [jq release gate](release-gate.jq) approves a release only when every required check passed. It reports all the blockers in one run. The [Node.js tests](toolchain.test.cjs) verify the locked tools and check the gate's success and failure paths.

## Verify permissions and checkpoint recovery after rebase

This is the end-to-end verification for the release-gate example. Start Docker, install `pack`, `jq`, and `sbx`, and sign in with `sbx login`. From the repository root, run the test.

```sh
bash scripts/test-rebase.sh release-gate-sandbox
```

The test builds a [custom shell workload](sandbox.Dockerfile) from each Buildpacks image and loads it as a local Docker Sandboxes template. It checks that the template retains the Buildpacks image's layers and that the replacement base's marker is visible **inside** the second sandbox.

The host test turns the deny rule in [`sandbox-policy.json`](sandbox-policy.json) into a sandbox-scoped network restriction. A control sandbox first verifies that the test host is reachable under the existing policy. Both test sandboxes then verify that the restricted host is blocked and that the other host remains reachable. The probes use `github.com` and `raw.githubusercontent.com`, so the existing policy must permit both for this test to establish a baseline.

[The release task](resume-release.sh) saves the blocked checklist report and a checkpoint in a temporary shared workspace. The test stops the first sandbox, rebases the image, and mounts that workspace in a fresh sandbox. It compares the saved report byte for byte and verifies that the task continues with the ready checklist. This checks recovery from a file-based checkpoint in a new shell workload. Agent conversation state and VM memory are separate from that checkpoint.

### What the test verifies

| Check | Passing result |
| --- | --- |
| Buildpacks toolchain | The workload built from the image can run the release checks with the locked tools. |
| Manifest-driven network policy | The control sandbox can reach the probe host. The generated rule blocks it both before and after rebase, while the other probe remains reachable. |
| Base-image rebase | The new sandbox sees the replacement base's marker, and the tool layer retains the same digest. |
| Checkpoint recovery | The new sandbox retains the earlier report byte for byte and uses the saved checkpoint to finish the ready checklist. |

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then run these commands from the repository root. The [lockfile](../../workspace/mise.lock) includes downloads for ARM64 and x86-64 on macOS and Linux.

```sh
cd workspace
mise trust
mise install --locked
mise exec -- node --test ../examples/release-gate/toolchain.test.cjs
mise exec -- jq -r -f ../examples/release-gate/release-gate.jq ../examples/release-gate/release-checklist.json
```

Expect four passing tests and `Release ready`. A pending optional task, such as publishing release notes, can remain open.

Run the gate against the [blocked checklist](release-checklist-blocked.json) from the same folder to see what would prevent a release.

```sh
mise exec -- jq -r -f ../examples/release-gate/release-gate.jq ../examples/release-gate/release-checklist-blocked.json
```

It prints the pending artifact checksum and failed staging smoke test, then exits with code 1 so a release job can stop.

## Build and run with Buildpacks

From the root of the [PoC checkout](../../README.md#get-the-code), start Docker and make sure `pack` is installed. These commands use the custom buildpack in [`buildpack/`](../../buildpack/buildpack.toml) and the Heroku builder. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build workspace-tools:local \
  --path ./workspace \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present

pack inspect-image workspace-tools:local
docker run --rm workspace-tools:local
```

The inspection lists `examples/mise-sandbox-toolchain` v0.0.1 and the `heroku/heroku:26` run image. The default command prints `v24.23.0`.

Use the jq packaged by the buildpack to check both fixtures from the repository root.

```sh
verify_release_gate() {
  docker run --rm -i --network none \
    --entrypoint /layers/examples_mise-sandbox-toolchain/tools/bin/jq \
    workspace-tools:local -r "$(cat examples/release-gate/release-gate.jq)" < "$1"
}

verify_release_gate examples/release-gate/release-checklist.json
verify_release_gate examples/release-gate/release-checklist-blocked.json
echo "$?"
```

The first run prints `Release ready`. The second prints both blockers and exits with code 1.

## Run in Docker Sandboxes

To inspect the tool kit step by step in Docker Sandboxes, start in Terminal at the root of the [PoC checkout](../../README.md#get-the-code). The `shell` workload uses your Docker sign-in.

### Buildpack

This walkthrough uses the custom Cloud Native Buildpack [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml). It builds with `heroku/builder:26` and uses `heroku/heroku:26` as the run image.

The buildpack detects `mise.toml`, installs the locked tools with Mise, and writes them to a layer in the image. [`build-kit.sh`](../../scripts/build-kit.sh) copies that layer into a kit. The kit's [`cnb-tools.yaml`](../../kit/cnb-tools.yaml) tells Docker Sandboxes to put the tools under `/opt/cnb-tools`.

### 1. Set up the tools

Install and start Docker Desktop. Install the `pack` and `sbx` command-line tools. [Docker setup](https://docs.docker.com/get-started/get-docker/), [Buildpacks pack setup](https://buildpacks.io/docs/install-pack/), [Docker Sandboxes setup](https://docs.docker.com/ai/sandboxes/install/)

```sh
docker version
docker buildx version
pack version
sbx version
sbx login
```

### 2. Build the kit

Docker Sandboxes uses Buildx to combine the kit with its shell workload. Create a builder with the `docker-container` driver so Buildx can export that image. If you already have one, use its name for `BUILDX_BUILDER` when you create the sandbox.

```sh
docker buildx create --name cnb-sandbox-poc-builder --driver docker-container
```

Build the tools and print the kit directory. Keep using the same Terminal window so `KIT_DIR` is still set. The first build downloads the builder and tools.

```sh
KIT_DIR="$(./scripts/build-kit.sh)"
printf '%s\n' "$KIT_DIR"
```

### 3. Start the sandbox and run the example

The last argument to `sbx create` shares the `examples/release-gate` folder, which contains the test and the checklist. Use a fresh sandbox name if you rebuild the kit and try again.

```sh
SANDBOX_NAME=cnb-tools-shell
BUILDX_BUILDER=cnb-sandbox-poc-builder sbx create \
  --name "$SANDBOX_NAME" --cpus 2 --memory 2g \
  --skills off --static-mcp none --kit "$KIT_DIR" shell "$PWD/examples/release-gate"

sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/node --test toolchain.test.cjs
sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/jq -r -f release-gate.jq release-checklist.json
```

The four tests should pass, and the checklist command should print `Release ready`. Try the blocked checklist with the same command.

```sh
sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/jq -r -f release-gate.jq release-checklist-blocked.json
```

When you finish, stop the shell sandbox from your host Terminal with `sbx stop "$SANDBOX_NAME"`.

### Try the same checks with Codex

To use Codex inside Docker Sandboxes, repeat the `sbx create` command with a fresh name such as `cnb-tools-codex` and replace `shell` with `codex`. Open it with `sbx run --name cnb-tools-codex` and sign in when prompted. Ask Codex to run the Node.js tests and both jq commands above, then explain whether each release can proceed and identify anything blocking it.

When you finish, run `sbx stop cnb-tools-codex` from your host Terminal.

## What I tested

All four tests passed with local Mise tools on macOS and with the kit in an ARM64 shell sandbox. The sandbox reported both blockers and returned exit code 1 for the blocked checklist. The kit contains Node.js 24.23.0, npm 11.21.3, and jq 1.8.2. An earlier version of the toolchain test also passed in a Codex sandbox.

- **Agent fix.** In a separate JavaScript sample, Codex changed only the function under test. Two of three tests failed before the edit, and all three passed afterward.
- **Image rebase.** `pack rebase` replaced the base layer of the ARM64 Buildpacks image with a second Heroku 26 runtime image that contained a marker file. The tool layer kept the same digest, and Node.js and jq still ran.
