# GitHub Actions workflow checks

This example uses jactionlint to check a [sample workflow](workflow.yml) and ShellCheck to check the shell command in its `run` step. The check reads the workflow locally. The sample shows how a GitHub Actions job could check a pull request commit for whitespace errors.

## Buildpack

None. Mise installs jactionlint and ShellCheck directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

When the workflow passes, the linter finishes quietly after printing the command it ran.
