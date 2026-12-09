terraform {
  required_version = ">= 1.16"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.13"
    }
  }
}

# Exercise the module as a child, as consumers do, without re-exporting
# unrelated sensitive Glue connection outputs from the test root.
variable "vpc_association" {
  description = "VPC and security-group inputs passed to the module under test."
  type        = any
}

module "glue_connection" {
  source = "../../.."

  providers = { aws = aws }

  name            = "example"
  region          = "us-east-1"
  type            = "NETWORK"
  properties      = {}
  vpc_association = var.vpc_association

  telemetry      = { enabled = false }
  resource_group = { enabled = false }
}

output "vpc_association" {
  description = "The VPC association created by the module under test."
  value       = module.glue_connection.vpc_association
}
