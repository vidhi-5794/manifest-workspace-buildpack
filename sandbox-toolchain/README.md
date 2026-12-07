# Try the Buildpacks tools in a Codex sandbox

This example gives Codex a workspace with known versions of Node.js and jq. The buildpack reads `workspace/mise.toml` and asks Mise to install the versions recorded in `workspace/mise.lock`. The build script then packages those tools as a Docker Sandbox Kit.

## 1. Get your machine ready

Install [Docker](https://docs.docker.com/get-started/get-docker/), [Buildpacks pack](https://buildpacks.io/docs/install-pack/), and the [Docker Sandboxes CLI](https://docs.docker.com/ai/sandboxes/install/). Start Docker, then check that these commands work in Terminal.

`sh
docker version
docker buildx version
pack version
sbx version
sbx login
`

If Docker asks you to sign in to Codex when you create the sandbox, finish that sign-in in your browser. Everyone using this repo signs in with their own account.

## 2. Build the kit

If you’re starting from GitHub, clone the PoC branch and open its `sandbox-toolchain/` folder.

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack/sandbox-toolchain
```

If you already have a Buildx builder that can export OCI images, use its name in step 3. Otherwise, create this builder once.

`sh
docker buildx create --name cnb-sandbox-poc-builder --driver docker-container
`

Then build the kit. The first build can take a few minutes while Docker and Mise download the builder and tools.

`sh
chmod +x buildpack/bin/detect buildpack/bin/build scripts/build-kit.sh
KIT_DIR="$(./scripts/build-kit.sh)"
printf '%s\n' "$KIT_DIR"
`

The script prints the path of the generated kit. Keep using the same terminal so `KIT_DIR` is still set.

## 3. Start the sandbox and run the test

`sh
BUILDX_BUILDER=cnb-sandbox-poc-builder sbx create \
  --name cnb-tools-demo --cpus 2 --memory 2g \
  --skills off --static-mcp none --kit "$KIT_DIR" codex "$PWD/demo"

sbx exec cnb-tools-demo /opt/cnb-tools/bin/node --test toolchain.test.cjs
`

Look for one passing test and zero failures. The test checks the Node.js and jq versions and uses jq to read a value from JSON. The `demo/` path is the folder Docker shares with the sandbox. Keep that path specific so Docker shares just the demo workspace.

If you rebuild the kit and want to try it again, choose a new sandbox name and use it in the test command too.

## 4. Open Codex

`sh
sbx run --name cnb-tools-demo
`

The tools from this kit are in `/opt/cnb-tools/bin`. For example, ask Codex to run `/opt/cnb-tools/bin/node --test toolchain.test.cjs` and explain what the test checks.

When you’re done, run `sbx stop cnb-tools-demo` from your host terminal.

## What I tested

The tools built on Apple Silicon, and the offline test passed in the local Codex sandbox with Node.js 24.23.0, npm 11.21.3, and jq 1.8.2. The lockfile also includes Linux x86-64 downloads. I tested the full sandbox run on ARM64.

The build script creates the kit under `.generated/`, which Git ignores. Base-image rebasing and agent-generated fixes are still to be tested.
