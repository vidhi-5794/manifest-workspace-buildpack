# Terraform and TFLint

This example checks a [Terraform configuration](main.tf) that builds a resource name from a service and an environment. It checks formatting, validates the configuration, and runs TFLint. The sample uses only inputs and an output, so you can run the checks locally.

## Buildpack

None. Mise installs Terraform and TFLint directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-without-docker-sandboxes-or-codex), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

Look for `Success! The configuration is valid.` from Terraform. TFLint is quiet when it finds no issues.
