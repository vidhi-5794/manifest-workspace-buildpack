# Check deployment defaults with Terraform and TFLint

Staging and production have different capacity requirements. This [Terraform configuration](main.tf) builds a deployment name, sets the replica count, and adds consistent tags. The [Terraform tests](release_plan.tftest.hcl) use local plans to check staging and production defaults and reject two replicas in production.

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install Terraform and TFLint from [`mise.lock`](mise.lock) into the image.

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The check verifies formatting, validates, and lints the configuration, then runs three Terraform tests. Look for `Success! 3 passed, 0 failed.`

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-terraform:local \
  --path ./examples/terraform \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-terraform:local
```

The container runs the same `mise run check` task using the tools installed in the image.
