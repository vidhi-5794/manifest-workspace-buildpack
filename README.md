# Try the Buildpacks tools in a local sandbox

This example gives a local Docker sandbox a workspace with known versions of Node.js and jq. The buildpack reads `workspace/mise.toml` and asks Mise to install the versions recorded in `workspace/mise.lock`. The build script packages those tools as a kit you can add to a sandbox.

## 1. Get your machine ready

Install [Docker](https://docs.docker.com/get-started/get-docker/), [Buildpacks pack](https://buildpacks.io/docs/install-pack/), and the [Docker Sandboxes CLI](https://docs.docker.com/ai/sandboxes/install/). Start Docker, then check that these commands work in Terminal.

```sh
docker version
docker buildx version
pack version
sbx version
sbx login
```

## 2. Build the kit

If you’re starting from GitHub, clone the PoC branch and open the repository folder.

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack
```

If you already have a Buildx builder that can export OCI images, use its name in step 3. Otherwise, create this builder once.

```sh
docker buildx create --name cnb-sandbox-poc-builder --driver docker-container
```

Then build the kit. The first build can take a few minutes while Docker and Mise download the builder and tools.

```sh
chmod +x buildpack/bin/detect buildpack/bin/build scripts/build-kit.sh
KIT_DIR="$(./scripts/build-kit.sh)"
printf '%s\n' "$KIT_DIR"
```

The script prints the path of the generated kit. Keep using the same terminal so `KIT_DIR` is still set.

## 3. Choose what to run

Start with `shell` if you want to try the tools without signing in to an AI service. To use Codex or [Claude Code](https://docs.docker.com/ai/sandboxes/agents/claude-code/), set `SANDBOX_AGENT` to `codex` or `claude` and sign in to that agent when prompted. Use a fresh sandbox name when switching agents.

```sh
SANDBOX_NAME=cnb-tools-shell
SANDBOX_AGENT=shell
BUILDX_BUILDER=cnb-sandbox-poc-builder sbx create \
  --name "$SANDBOX_NAME" --cpus 2 --memory 2g \
  --skills off --static-mcp none --kit "$KIT_DIR" "$SANDBOX_AGENT" "$PWD/demo"

sbx exec "$SANDBOX_NAME" /opt/cnb-tools/bin/node --test toolchain.test.cjs
```

Look for one passing test and zero failures. The test checks the Node.js and jq versions and uses jq to read a value from JSON. The `demo/` path is the folder Docker shares with the sandbox. Keep that path specific so Docker shares just the demo workspace.

If you rebuild the kit and want to try it again, choose a new sandbox name and use it in the test command too.

## 4. Open the sandbox

```sh
sbx run --name "$SANDBOX_NAME"
```

The tools from this kit are in `/opt/cnb-tools/bin`. Run `/opt/cnb-tools/bin/node --test toolchain.test.cjs` in the shell, or ask your coding agent to run it and explain what it checks.

When you’re done, run `sbx stop "$SANDBOX_NAME"` from your host terminal.

## What I tested

The offline test passed on Apple Silicon in both the shell and Codex sandboxes. The kit contains Node.js 24.23.0, npm 11.21.3, and jq 1.8.2. The lockfile also includes Linux x86-64 downloads. I tested the full sandbox run on ARM64.

- **Agent fix.** I gave Codex a small JavaScript bug inside the sandbox. It changed only the function under test. Two of the three original tests failed before the edit, and all three passed afterward.
- **Image rebase.** I used `pack rebase` on the ARM64 Buildpacks image with a second Heroku-26 runtime image that added a test marker file. I verified that the base layer changed, the tool layer kept the same digest, and Node.js and jq still ran. This rebased the Buildpacks image that supplies the tools. The sandbox itself uses Docker's Codex or shell workload as its base.

The build script creates the kit under `.generated/`, which Git ignores.
