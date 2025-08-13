locals {
  project_name = "dreamlabs-challenge"

  common_tags = {
    Project     = local.project_name
    ManagedBy   = "Terraform"
  }
}