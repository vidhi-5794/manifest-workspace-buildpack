# Mise and Buildpacks examples

These examples show how to install the tools a project needs from `mise.toml` and `mise.lock`. You can run the examples directly in Terminal. The Node.js and jq demo also shows how to package the tools with a Cloud Native Buildpack and run them in Docker Sandboxes.

## Get the code

```sh
git clone --branch poc/mise-sandbox-toolchain https://github.com/vidhi-5794/manifest-workspace-buildpack.git
cd manifest-workspace-buildpack
```

## Run without Docker Sandboxes or Codex

Install Mise and open Terminal at the repository root. Mise can install the tools and run the checks directly on your machine. [Mise installation guide](https://mise.jdx.dev/installing-mise.html)

For example, start with Python.

```sh
cd examples/python
mise trust
mise install --locked
mise run check
```

`mise trust` approves the example's configuration. `mise install --locked` downloads the tools recorded in its lockfile. `mise run check` runs the test or lint commands defined by the example. These examples use Mise directly. The Java example also downloads Maven plugins and test dependencies on its first run.

| Example | What it does |
| --- | --- |
| [Python and uv](examples/python/README.md) | Run unit tests for a word counter. |
| [ShellCheck and shfmt](examples/shell/README.md) | Lint, format-check, and run a shell script. |
| [Go and golangci-lint](examples/go/README.md) | Test, lint, and run a command that reads JSON. |
| [Java and Maven](examples/java/README.md) | Compile a Java project and run its unit tests. |
| [Terraform and TFLint](examples/terraform/README.md) | Format-check, validate, and lint a Terraform configuration. |
| [GitHub Actions workflow checks](examples/github-actions/README.md) | Check a workflow file and its shell command locally. |
| [Node.js and jq on an Apple Silicon Mac](demo/README.md#run-directly-on-an-apple-silicon-mac) | Run the toolchain test using the Mac versions of Node.js and jq. |

## Run in Docker Sandboxes

The sandbox example uses this repository's custom Mise buildpack to package Node.js and jq into a kit. The walkthrough shows how to start a shell sandbox, verify the tool versions, and use jq to find pending items in a sample release checklist. [Node.js and jq sandbox walkthrough](demo/README.md#run-in-docker-sandboxes)
