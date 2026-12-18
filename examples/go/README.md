# Check rollout readiness with Go and golangci-lint

A rollout can look healthy while one service still has fewer ready replicas than requested. This [Go command](main.go) reads a [saved rollout snapshot](sample.json) and prints each service's ready and desired replica counts. It distinguishes a ready rollout, an unfinished rollout, and an invalid snapshot with exit codes 0, 1, and 2.

## Buildpack

None. Mise installs Go and golangci-lint directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The tests cover ready and pending rollouts and invalid input. The sample prints `Rollout ready: 2 service(s)` after the tests and lint check pass.
