# Try the Buildpacks toolchain

This example gives a local Docker sandbox a workspace with known versions of Node.js and jq. The buildpack reads `workspace/mise.toml` and asks Mise to install the versions recorded in `workspace/mise.lock`. The build script packages those tools as a kit you can add to a sandbox.

## Get the code

If you’re starting from GitHub, clone the PoC branch and open the repository folder.

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack
```

## Run the demo directly on an Apple Silicon Mac

[Install Mise](https://mise.jdx.dev/installing-mise.html), then run these commands in Terminal from the repository folder. Mise installs the Mac versions of Node.js and jq, and Node.js runs the test.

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

The Mac downloads are added to the copy of the lockfile in the temporary folder. The copied test finds jq on the path set by Mise. Look for one passing test and zero failures. It checks Node.js 24.23.0, jq 1.8.2, and that jq can read a value from JSON.

## Run more examples with Mise

- **Python and uv** run two unit tests for a word counter. Start in [`examples/python`](examples/python).
- **ShellCheck and shfmt** check a shell script for mistakes and formatting, then run it. Start in [`examples/shell`](examples/shell).
- **Go and golangci-lint** test, lint, and run a command that counts tasks in a JSON file. Start in [`examples/go`](examples/go).
- **Java and Maven** compile a small Java project and run its unit tests. Start in [`examples/java`](examples/java).
- **Terraform and TFLint** check the formatting and validity of a configuration that builds a resource name from two inputs. Start in [`examples/terraform`](examples/terraform).
- **jactionlint and ShellCheck** check a sample GitHub Actions workflow and the shell command it contains. Start in [`examples/github-actions`](examples/github-actions).

From the example folder you chose, run these commands in Terminal.

```sh
mise trust
mise install --locked
mise run check
```

Each example has its own `mise.toml` and `mise.lock` for Apple Silicon Macs and Linux on ARM64 and x86-64. The first install downloads the tools. The Java check also downloads Maven plugins and test dependencies on its first run.

## Run the demo in Docker Sandboxes

### 1. Get your machine ready

Install [Docker](https://docs.docker.com/get-started/get-docker/), [Buildpacks pack](https://buildpacks.io/docs/install-pack/), and the [Docker Sandboxes CLI](https://docs.docker.com/ai/sandboxes/install/). Start Docker, then check that these commands work in Terminal.

```sh
docker version
docker buildx version
pack version
sbx version
sbx login
```

### 2. Build the kit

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

### 3. Choose what to run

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

### 4. Open the sandbox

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
