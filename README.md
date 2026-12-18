# Mise and Buildpacks examples

Use Mise to install each example's pinned tools and run its checks directly in Terminal. The tool versions are recorded in `mise.toml` and `mise.lock`.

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
| [Python and uv](examples/python/README.md) | Run unit tests for a word counter. |
| [ShellCheck and shfmt](examples/shell/README.md) | Lint, format-check, and run a shell script. |
| [Go and golangci-lint](examples/go/README.md) | Test, lint, and run a command that reads JSON. |
| [Java and Maven](examples/java/README.md) | Compile a Java project and run its unit tests. |
| [Terraform and TFLint](examples/terraform/README.md) | Format-check, validate, and lint a Terraform configuration. |
| [GitHub Actions workflow checks](examples/github-actions/README.md) | Check a workflow file and its shell command locally. |
| [Node.js and jq on an Apple Silicon Mac](demo/README.md#run-directly-on-an-apple-silicon-mac) | Check the tool versions and list pending release tasks. |

## Optional sandbox walkthrough

The Node.js and jq example also shows how to package the same tools with the custom Mise buildpack and run the checklist in Docker Sandboxes. You can run it in a shell or ask Codex to run it inside the sandbox. [Node.js and jq sandbox walkthrough](demo/README.md#run-in-docker-sandboxes)
