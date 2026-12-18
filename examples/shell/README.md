# ShellCheck and shfmt

This example checks a [shell script](check-tools.sh) that tells you whether a command is available. ShellCheck looks for shell mistakes. shfmt checks the formatting. The last step runs the script.

## Buildpack

None. Mise installs ShellCheck and shfmt directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The first two checks are quiet when they pass. The script prints `shellcheck is on PATH` and `shfmt is on PATH`.
