# Check deployment defaults with Terraform and TFLint

Staging and production have different capacity requirements. This [Terraform configuration](main.tf) builds a deployment name, sets the replica count, and adds consistent tags. The [Terraform tests](release_plan.tftest.hcl) use local plans to check staging and production defaults and reject two replicas in production.

## Buildpack

None. Mise installs Terraform and TFLint directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The check verifies formatting, validates, and lints the configuration, then runs three Terraform tests. Look for `Success! 3 passed, 0 failed.`
