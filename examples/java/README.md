# Test an HTTP retry policy with Java and Maven

A client needs to recover from a temporary outage without repeating a request that could create a second charge. The [retry policy](src/main/java/example/RetryPolicy.java) schedules up to three retries for selected transient responses to idempotent requests. It returns the delay for the caller to use.

## Buildpack

None. Mise installs the Eclipse Temurin JDK and Maven directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

Maven downloads its build plugins and JUnit on the first run. Four tests cover backoff, a non-idempotent `POST`, the retry limit, and permanent errors. Look for `Tests run: 4, Failures: 0` and `BUILD SUCCESS`.
