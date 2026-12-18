# Java and Maven

Maven compiles a small [Java project](pom.xml) and runs two JUnit tests for a method that converts minutes to seconds.

## Buildpack

None. Mise installs the Eclipse Temurin JDK and Maven directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

Maven downloads its build plugins and JUnit on the first run. Look for `Tests run: 2, Failures: 0` and `BUILD SUCCESS`.
