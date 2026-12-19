# Check a pull request workflow

The [sample workflow](workflow.yml) runs release checks for Python, shell, Go, Terraform, and Kubernetes in a GitHub Actions matrix. Each job enters one example folder, installs its locked tools with Mise, and runs its checks. An error in one job still leaves the other jobs free to finish and report their results. jactionlint checks the workflow structure, and ShellCheck checks the shell commands.

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install jactionlint and ShellCheck from [`mise.lock`](mise.lock) into the image.

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The command checks the workflow file locally. When it passes, the linter finishes quietly after printing the command it ran.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-github-actions:local \
  --path ./examples/github-actions \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-github-actions:local
```

The container runs the same `mise run check` task using the tools installed in the image.
