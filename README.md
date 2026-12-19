# Mise and Buildpacks examples

These examples follow common tasks when getting a service ready for release. Use Mise to install each example's pinned tools and run its checks directly in Terminal. The tool versions are recorded in `mise.toml` and `mise.lock`.

## Buildpacks used

| Workflow | Buildpack | Builder and run image |
| --- | --- | --- |
| Run the local examples with Mise | None. Mise installs the tools directly. | |
| Run an example's checks in a Buildpacks image | [Custom Mise buildpack](buildpack/buildpack.toml) | Most examples use Heroku 26. The [shell example](examples/shell/README.md#run-with-buildpacks) uses Paketo Jammy Base. |
| Build the Node.js and jq image or package it for Docker Sandboxes | [`examples/mise-sandbox-toolchain` v0.0.1](buildpack/buildpack.toml) | `heroku/builder:26` builds the image on the `heroku/heroku:26` run image. |

In the PoC build, `--buildpack ./buildpack` selects the custom buildpack and `--builder heroku/builder:26` selects Heroku's build environment. The [detect script](buildpack/bin/detect) looks for `mise.toml`. The [build script](buildpack/bin/build) installs the tools from the example's lockfile. With `--env MISE_BUILD_CHECK=1`, the image runs the example's `mise run check` task. The workspace image also supports the Node.js and jq tool layer used by the sandbox kit.

## Get the code

For a new checkout, clone the PoC branch.

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack
```

If you already have a checkout, run these commands from the repository root.

```sh
git fetch origin
git switch poc/mise-sandbox-toolchain
git branch --show-current
```

The branch name should be `poc/mise-sandbox-toolchain`.

## Run locally

Install Mise and open Terminal at the repository root. Mise can install the tools and run the checks directly on your machine. [Mise installation guide](https://mise.jdx.dev/installing-mise.html)

For example, start with Python.

```sh
cd examples/python
mise trust
mise install --locked
mise run check
```

`mise trust` approves the example's configuration. `mise install --locked` downloads the tools recorded in its lockfile. `mise run check` runs the checks defined by the example. The Java example also downloads Maven plugins and test dependencies on its first run.

| Example | What it does |
| --- | --- |
| [Python and uv](examples/python/README.md) | Combine JUnit test reports from separate CI jobs and flag failures. |
| [ShellCheck and shfmt](examples/shell/README.md) | Catch missing staging environment variables before deployment. |
| [Go and golangci-lint](examples/go/README.md) | Check whether every service in a rollout has enough ready replicas. |
| [Java and Maven](examples/java/README.md) | Test when a client should retry a failed HTTP request. |
| [Terraform and TFLint](examples/terraform/README.md) | Validate deployment defaults and require at least three replicas in production. |
| [Kubernetes staging review](examples/kubernetes/README.md) | Use Kustomize, kubeconform, yq, and jq to validate the manifests and catch rollout blockers. |
| [GitHub Actions workflow checks](examples/github-actions/README.md) | Lint a pull request workflow that runs the release checks in a CI matrix. |
| [Node.js and jq release gate](examples/release-gate/README.md#run-locally) | Block a release when required checks are pending or failed. |

## Run the Buildpacks image in Docker

Each guide above has a **Run with Buildpacks** section with the command for that example. The commands below build the Node.js and jq workspace image.

From the PoC checkout with Docker running and `pack` installed, build the Node.js and jq image and run it. The example targets ARM64. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build workspace-tools:local \
  --path ./workspace \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present

docker run --rm workspace-tools:local
```

The container's default command prints `v24.23.0`. To see the buildpack ID and run image in the image metadata, run `pack inspect-image workspace-tools:local`.

## Verify a rebase

Run the [shared test](scripts/test-rebase.sh) from the repository root with Docker, `pack`, and `jq` installed. The three cases cover the [release gate](examples/release-gate/README.md), the [Go example on Heroku](examples/go/README.md#run-with-buildpacks), and the [shell example on Paketo](examples/shell/README.md#run-with-buildpacks). The commands default to ARM64. Pass `linux/amd64` after the example name to target x86-64.

```sh
bash scripts/test-rebase.sh release-gate
bash scripts/test-rebase.sh go
bash scripts/test-rebase.sh shell
```

The test builds the example against a temporary run-image tag, then updates that tag with a compatible image that contains a marker file. It rebases a copy, compares the before-and-after digests, and runs the resulting container. A passing run confirms that the base layer changed, the marker is present, the tool layer is present with the same digest, and the example still runs.

## Optional example with Docker Sandboxes or Codex

The same release gate can run in a Docker shell sandbox or with Codex inside that sandbox. This walkthrough packages Node.js and jq with the custom Mise buildpack. [Run the release gate with Docker Sandboxes or Codex](examples/release-gate/README.md#run-in-docker-sandboxes)

The release gate also has a test that loads the rebased image as a custom sandbox workload, checks a manifest-generated network restriction, and resumes the release task from a saved checkpoint. [Verify permissions and checkpoint recovery](examples/release-gate/README.md#verify-permissions-and-checkpoint-recovery-after-rebase)
