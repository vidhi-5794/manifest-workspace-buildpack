# Build a developer workspace from a manifest

To try the Mise toolchain inside a local Codex sandbox, start with the [sandbox walkthrough](sandbox-toolchain/README.md).

The build input is `workspace/workspace.toml`. The buildpack detects the manifest, installs the requested version of jq, and sets `jq --version` as the image's default command. This example supports jq 1.8.2 on Linux amd64 and checks the downloaded binary against the SHA-256 digest in the [official release](https://github.com/jqlang/jq/releases/tag/jq-1.8.2).

## Build and run

Open Terminal in this directory with Docker running and the `pack` CLI installed. On an Apple Silicon Mac, Docker runs the Linux amd64 image through emulation.

```sh
chmod +x buildpack/bin/detect buildpack/bin/build

pack build manifest-workspace-sample:local \
  --path ./workspace \
  --buildpack ./buildpack \
  --builder cnbs/sample-builder:resolute \
  --platform linux/amd64 \
  --pull-policy if-not-present

docker run --rm --platform linux/amd64 manifest-workspace-sample:local
```

The container should print `jq-1.8.2`. To test a JSON query with the installed executable, run:

```sh
printf '%s\n' '{"workspace":"ready"}' |
  docker run --rm -i --platform linux/amd64 \
    --entrypoint /layers/examples_manifest-workspace/jq/bin/jq \
    manifest-workspace-sample:local -er .workspace
```

Expected output: `ready`.

`workspace.toml` is the input format for this example. The buildpack's `detect` and `build` scripts are separate from the build input.
