terraform {
  required_version = "~> 1.17.0"
}

variable "deployment" {
  description = "The service name, environment, and optional replica count."
  type = object({
    service     = string
    environment = string
    replicas    = optional(number)
  })
  default = {
    service     = "checkout"
    environment = "staging"
  }

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.deployment.service))
    error_message = "Use a lowercase service name with letters, digits, or hyphens."
  }

  validation {
    condition     = contains(["dev", "staging", "prod"], var.deployment.environment)
    error_message = "Choose dev, staging, or prod."
  }

  validation {
    condition = var.deployment.replicas == null ? true : (
      floor(var.deployment.replicas) == var.deployment.replicas &&
      var.deployment.replicas >= (var.deployment.environment == "prod" ? 3 : 1)
    )
    error_message = "Set a whole number of replicas, at least three in prod and one elsewhere."
  }
}

output "release_plan" {
  description = "The deployment name, replica count, and shared resource tags."
  value = {
    name     = "${var.deployment.service}-${var.deployment.environment}"
    replicas = coalesce(var.deployment.replicas, var.deployment.environment == "prod" ? 3 : 1)
    tags = {
      service     = var.deployment.service
      environment = var.deployment.environment
    }
  }
}
