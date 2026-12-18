# Node.js and jq release checklist

This example runs a [toolchain test](toolchain.test.cjs) for the pinned Node.js and jq versions, then uses jq to list pending items in a [sample release checklist](release-checklist.json).

## Run directly on an Apple Silicon Mac

Install Mise using the [setup instructions](../README.md#run-locally), then run these commands from the repository root. Mise reads [`mise.toml`](../workspace/mise.toml) and installs the tools directly on your Mac. The commands add the Mac downloads to a temporary copy of [`mise.lock`](../workspace/mise.lock) and tell the copied test to find jq through Mise.

```sh
demo_dir="$(mktemp -d /tmp/buildpacks-native-demo.XXXXXXXX)"
cp workspace/mise.toml workspace/mise.lock demo/release-checklist.json "$demo_dir/"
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
  mise exec -- jq -r '.checks[] | select(.status == "pending") | .name' release-checklist.json
)
```

Expect one passing test for Node.js 24.23.0 and jq 1.8.2. The last command prints `Publish release notes` and `Tag the release`, the two pending items.

## Run in Docker Sandboxes

To try the same checks in Docker Sandboxes, start in Terminal at the repository root. The `shell` workload uses your Docker sign-in.

### Buildpack

This walkthrough uses the custom Cloud Native Buildpack [`examples/mise-sandbox-toolchain`](../buildpack/buildpack.toml). It builds with `heroku/builder:26` and uses `heroku/heroku:26` as the run image.

The buildpack detects `mise.toml`, installs the locked tools with Mise, and writes them to a layer in the image. [`build-kit.sh`](../scripts/build-kit.sh) copies that layer into a kit. The kit's [`cnb-tools.yaml`](../kit/cnb-tools.yaml) tells Docker Sandboxes to put the tools under `/opt/cnb-tools`.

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

When you finish, stop the shell sandbox from your host Terminal with `sbx stop "$SANDBOX_NAME"`.

### Try the same checks with Codex

To use Codex inside Docker Sandboxes, repeat the `sbx create` command with a fresh name such as `cnb-tools-codex` and replace `shell` with `codex`. Open it with `sbx run --name cnb-tools-codex` and sign in when prompted. Ask Codex to run the toolchain test with `/opt/cnb-tools/bin/node` and list the pending release tasks in `release-checklist.json` with `/opt/cnb-tools/bin/jq`.

When you finish, run `sbx stop cnb-tools-codex` from your host Terminal.

## What I tested

On an Apple Silicon Mac, I ran the toolchain test and the checklist directly with Mise and in a shell sandbox. The toolchain test also passed in a Codex sandbox. The kit contains Node.js 24.23.0, npm 11.21.3, and jq 1.8.2. The lockfile also includes Linux x86-64 downloads.

- **Agent fix.** In a separate JavaScript sample, Codex changed only the function under test. Two of three tests failed before the edit, and all three passed afterward.
- **Image rebase.** `pack rebase` replaced the base layer of the ARM64 Buildpacks image with a second Heroku 26 runtime image that contained a marker file. The tool layer kept the same digest, and Node.js and jq still ran.
