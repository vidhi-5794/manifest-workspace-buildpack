# Go and golangci-lint

This example runs a small [Go command](main.go) that counts tasks in a JSON file. The check runs the unit tests, lints the code, and runs the command against [`sample.json`](sample.json).

## Buildpack

None. Mise installs Go and golangci-lint directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The tests cover a valid task list and malformed JSON. Look for `0 issues.` from golangci-lint and `3 tasks` from the command.
