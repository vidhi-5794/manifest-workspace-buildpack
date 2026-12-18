# Check a pull request workflow

The [sample workflow](workflow.yml) runs release checks for Python, shell, Go, Terraform, and Kubernetes in a GitHub Actions matrix. Each job enters one example folder, installs its locked tools with Mise, and runs its checks. An error in one job still leaves the other jobs free to finish and report their results. jactionlint checks the workflow structure, and ShellCheck checks the shell commands.

## Buildpack

None. Mise installs jactionlint and ShellCheck directly on your machine from [`mise.lock`](mise.lock).

## Run it

Install Mise using the [setup instructions](../../README.md#run-locally), then open Terminal in this example folder.

```sh
mise trust
mise install --locked
mise run check
```

The command checks the workflow file locally. When it passes, the linter finishes quietly after printing the command it ran.
