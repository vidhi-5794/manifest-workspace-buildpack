# Check rollout readiness with Go and golangci-lint

A rollout can look healthy while one service still has fewer ready replicas than requested. This [Go command](main.go) reads a [saved rollout snapshot](sample.json) and prints each service's ready and desired replica counts. It distinguishes a ready rollout, an unfinished rollout, and an invalid snapshot with exit codes 0, 1, and 2.

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install Go and golangci-lint from [`mise.lock`](mise.lock) into the image.

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The tests cover ready and pending rollouts and invalid input. The sample prints `Rollout ready: 2 service(s)` after the tests and lint check pass.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-go:local \
  --path ./examples/go \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-go:local
```

The container runs the same `mise run check` task using the tools installed in the image.
