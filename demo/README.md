# Node.js and jq release checklist

This example checks the pinned Node.js and jq versions, then uses jq to list pending items in a [sample release checklist](release-checklist.json). You can run the [toolchain test](toolchain.test.cjs) directly on an Apple Silicon Mac. The Docker Sandboxes walkthrough also shows how to package the tools with a Buildpack and use them to process the checklist.

## Buildpack

- **Direct Mac run.** Mise installs the tools directly from [`mise.toml`](../workspace/mise.toml) and a local copy of [`mise.lock`](../workspace/mise.lock).
- **Docker Sandboxes run.** This uses the custom Cloud Native Buildpack [`examples/mise-sandbox-toolchain`](../buildpack/buildpack.toml). It builds with `heroku/builder:26` and uses `heroku/heroku:26` as the run image.

The buildpack detects `mise.toml`, installs the locked tools with Mise, and writes them to a layer in the image. [`build-kit.sh`](../scripts/build-kit.sh) copies that layer into a kit. The kit's [`cnb-tools.yaml`](../kit/cnb-tools.yaml) tells Docker Sandboxes to put the tools under `/opt/cnb-tools` in its shell workload.

## Run directly on an Apple Silicon Mac

Install Mise using the [setup instructions](../README.md#run-without-docker-sandboxes-or-codex), then run these commands from the repository root. This adds the Mac downloads to a temporary copy of the lockfile and tells the copied test to find jq through Mise.

```sh
demo_dir="$(mktemp -d /tmp/buildpacks-native-demo.XXXXXXXX)"
cp workspace/mise.toml workspace/mise.lock "$demo_dir/"
sed -e 's|/opt/cnb-tools/bin/jq|jq|' \
    -e 's|inside the sandbox|on macOS|' \
    demo/toolchain.test.cjs > "$demo_dir/toolchain.test.cjs"

(
  set -e
  cd "$demo_dir"
  mise trust
  mise lock --platform linux-arm64,linux-x64,macos-arm64
  mise install --locked
  mise exec -- node --test toolchain.test.cjs
)
```

Expect one passing test. It checks Node.js 24.23.0, jq 1.8.2, and that jq can read a value from JSON.

## Run in Docker Sandboxes

Start in Terminal at the repository root. The `shell` workload runs the example with Docker Sandboxes and uses your Docker sign-in.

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

The last argument to `sbx create` shares the `demo` folder, which contains the test and the checklist. Use a fresh sandbox name if you rebuild the kit and try again.

```sh
SANDBOX_NAME=cnb-tools-shell
BUILDX_BUILDER=cnb-sandbox-poc-builder sbx create \
  --name "$SANDBOX_NAME" --cpus 2 --memory 2g \
  --skills off --static-mcp none --kit "$KIT_DIR" shell "$PWD/demo"

sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/node --test toolchain.test.cjs
sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/jq -r \
  '.checks[] | select(.status == "pending") | .name' release-checklist.json
```

The test should pass. The checklist command should print the two pending items.

```text
Publish release notes
Tag the release
```

### 4. Open a shell or stop the sandbox

Use `sbx run --name "$SANDBOX_NAME"` to open the sandbox and rerun the commands interactively. Use `sbx stop "$SANDBOX_NAME"` from your host Terminal when you finish.

To try Codex or Claude Code, create a new sandbox with a fresh name and use `codex` or `claude` in place of `shell`. Open the new sandbox with `sbx run --name` and sign in to the agent when prompted.

## What I tested

I rebuilt the ARM64 kit on an Apple Silicon Mac and ran the toolchain test and checklist command in a shell sandbox. The toolchain test also passed in a Codex sandbox. The kit contains Node.js 24.23.0, npm 11.21.3, and jq 1.8.2. The lockfile also includes Linux x86-64 downloads.

- **Agent fix.** In a separate JavaScript sample, Codex changed only the function under test. Two of three tests failed before the edit, and all three passed afterward.
- **Image rebase.** `pack rebase` replaced the base layer of the ARM64 Buildpacks image with a second Heroku 26 runtime image that contained a marker file. The tool layer kept the same digest, and Node.js and jq still ran.
