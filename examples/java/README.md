# Test an HTTP retry policy with Java and Maven

A client needs to recover from a temporary outage without repeating a request that could create a second charge. The [retry policy](src/main/java/example/RetryPolicy.java) schedules up to three retries for selected transient responses to idempotent requests. It returns the delay for the caller to use.

## Buildpack

The [`examples/mise-sandbox-toolchain`](../../buildpack/buildpack.toml) uses `heroku/builder:26` to install the Eclipse Temurin JDK and Maven from [`mise.lock`](mise.lock) into the image.

## Run locally

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

Maven downloads its build plugins and JUnit on the first run. Four tests cover backoff, a non-idempotent `POST`, the retry limit, and permanent errors. Look for `Tests run: 4, Failures: 0` and `BUILD SUCCESS`.

## Run with Buildpacks

Start Docker and run these commands from the repository root with `pack` installed. On an x86-64 Docker host, use `--platform linux/amd64`.

```sh
pack build mise-example-java:local \
  --path ./examples/java \
  --buildpack ./buildpack \
  --builder heroku/builder:26 \
  --platform linux/arm64 \
  --pull-policy if-not-present \
  --env MISE_BUILD_CHECK=1

docker run --rm mise-example-java:local
```

The container runs the same `mise run check` task using the tools installed in the image.
