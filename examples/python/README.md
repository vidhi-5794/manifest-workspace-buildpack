# Python and uv

This example counts words without distinguishing uppercase and lowercase. uv runs the two unit tests for the [word counter](word_count.py) using the Python version pinned in [`mise.toml`](mise.toml).

## Buildpack

None. Mise installs Python and uv directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

Look for `Ran 2 tests` and `OK`. The tests check repeated words and input containing only whitespace.
