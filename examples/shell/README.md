# Check staging configuration with ShellCheck and shfmt

An app can fail to start when a staging environment is missing a required variable. This [shell script](check-env.sh) compares the [required variable names](required-variables.txt) with a file of `KEY=value` pairs. It reads the file as text and reports only the names of missing or empty variables.

## Buildpack

None. Mise installs ShellCheck and shfmt directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

ShellCheck and shfmt check the script first. The complete staging file passes with `All 3 required variables are set`. The check also verifies that the incomplete fixture reports `API_TOKEN` and `LOG_LEVEL` and exits with code 1.
