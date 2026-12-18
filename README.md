# Mise and Buildpacks examples

These examples follow common tasks when getting a service ready for release. Use Mise to install each example's pinned tools and run its checks directly in Terminal. The tool versions are recorded in `mise.toml` and `mise.lock`.

## Get the code

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack
```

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
| [GitHub Actions workflow checks](examples/github-actions/README.md) | Lint a pull request workflow that runs the release checks in a CI matrix. |
| [Node.js and jq release gate](demo/README.md#run-locally) | Block a release when required checks are pending or failed. |

## Optional example with Docker Sandboxes or Codex

The same release gate can run in a Docker shell sandbox or with Codex inside that sandbox. This walkthrough packages Node.js and jq with the custom Mise buildpack. [Run the release gate with Docker Sandboxes or Codex](demo/README.md#run-in-docker-sandboxes)
