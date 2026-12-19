# Check staging configuration with ShellCheck and shfmt

An app can fail to start when a staging environment is missing a required variable. This [shell script](check-env.sh) compares the [required variable names](required-variables.txt) with a file of `KEY=value` pairs. It reads the file as text and reports only the names of missing or empty variables.

## Buildpack

The [`examples/mise-sandbox-toolchain` buildpack](../../buildpack/buildpack.toml) installs ShellCheck and shfmt from [`mise.lock`](mise.lock). This example uses Paketo's Jammy Base builder and its `run-jammy-base` run image. [Paketo builder](https://github.com/paketo-buildpacks/builder-jammy-buildpackless-base)

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

ShellCheck and shfmt check the script first. The complete staging file passes with `All 3 required variables are set`. The check also verifies that the incomplete fixture reports `API_TOKEN` and `LOG_LEVEL` and exits with code 1.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-shell:local \
  --path ./examples/shell \
  --buildpack ./buildpack \
  --builder paketobuildpacks/builder-jammy-buildpackless-base:latest \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-shell:local
```

The container runs the same `mise run check` task using the tools installed in the image.
