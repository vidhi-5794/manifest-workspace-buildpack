terraform {
  required_version = "~> 1.17.0"
}

variable "service" {
  description = "The short name of the service."
  type        = string
  default     = "inventory"
}

variable "environment" {
  description = "The environment where the service runs."
  type        = string
  default     = "dev"
}

output "resource_name" {
  description = "A resource name made from the service and environment."
  value       = "${var.service}-${var.environment}"
}
