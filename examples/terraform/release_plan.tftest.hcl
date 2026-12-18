run "staging_defaults" {
  command = plan

  assert {
    condition     = output.release_plan.name == "checkout-staging" && output.release_plan.replicas == 1
    error_message = "Staging should use one replica by default."
  }
}

run "production_defaults" {
  command = plan

  variables {
    deployment = {
      service     = "checkout"
      environment = "prod"
    }
  }

  assert {
    condition     = output.release_plan.replicas == 3 && output.release_plan.tags.environment == "prod"
    error_message = "Production should use three replicas and a prod environment tag."
  }
}

run "reject_too_few_production_replicas" {
  command = plan

  variables {
    deployment = {
      service     = "checkout"
      environment = "prod"
      replicas    = 2
    }
  }

  expect_failures = [var.deployment]
}
