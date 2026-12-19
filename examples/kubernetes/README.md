# Review Kubernetes manifests before a staging rollout

A Kubernetes file can pass schema validation and still cause a broken rollout. This example reviews the Deployment and Service for a checkout API before the rollout reaches a cluster. The [base manifests](base/kustomization.yaml) are shared, and each staging overlay supplies release-specific settings.

| Tool | What it does in the review |
| --- | --- |
| Kustomize | Renders the Deployment and Service with the staging settings applied. |
| kubeconform | Checks the rendered files against the Kubernetes 1.35.0 schemas. |
| yq | Converts the rendered YAML documents to JSON for the policy check. |
| jq | Checks the image digest, readiness probe, and whether the Service selector matches the Deployment's pods. |

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install all four tools from [`mise.lock`](mise.lock) into the image. The review processes local files and fetches Kubernetes schemas from a pinned revision. [Schema source](https://github.com/yannh/kubernetes-json-schema/tree/d1c4696e4196b30341bd6831f1eaead0585ce936/v1.35.0-standalone-strict)

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The staging overlay should report two valid resources and print `Staging manifest checks passed`.

Run the [blocked overlay](overlays/blocked/kustomization.yaml) to see what the review catches.

```sh
mise exec -- sh check-release.sh overlays/blocked
```

Both resources still pass schema validation. The policy reports a mutable image tag, a missing readiness probe, and a Service selector that matches none of the Deployment's pods. The command exits with code 1 so a pull request check can fail before deployment.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-kubernetes:local \
  --path ./examples/kubernetes \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-kubernetes:local
```

The container runs the same `mise run check` task using the tools installed in the image.
