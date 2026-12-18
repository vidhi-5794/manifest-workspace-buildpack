# Summarize CI test reports with Python and uv

When unit and integration tests run in separate CI jobs, failure details can be scattered across several reports. This [Python command](summarize_junit.py) combines two JUnit XML reports, counts passed and skipped tests, and prints the names of failed tests and setup errors. It returns a nonzero exit code if the reports contain failures or cannot be read.

## Buildpack

None. Mise installs Python and uv directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The three unit tests cover combining reports, surfacing failures and setup errors, and rejecting an empty report. The supplied reports produce `4 tests: 3 passed, 0 failed, 1 skipped`.
