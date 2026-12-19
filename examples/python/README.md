# Summarize CI test reports with Python and uv

When unit and integration tests run in separate CI jobs, failure details can be scattered across several reports. This [Python command](summarize_junit.py) combines two JUnit XML reports, counts passed and skipped tests, and prints the names of failed tests and setup errors. It returns a nonzero exit code if the reports contain failures or cannot be read.

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install Python and uv from [`mise.lock`](mise.lock) into the image.

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The three unit tests cover combining reports, surfacing failures and setup errors, and rejecting an empty report. The supplied reports produce `4 tests: 3 passed, 0 failed, 1 skipped`.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-python:local \
  --path ./examples/python \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-python:local
```

The container runs the same `mise run check` task using the tools installed in the image.
