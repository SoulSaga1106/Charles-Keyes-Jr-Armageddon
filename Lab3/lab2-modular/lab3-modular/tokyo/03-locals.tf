locals {
  region_name = "tokyo"
  prefix      = "shinjuku"

  common_tags = {
    Project     = var.project_name
    Environment = "lab3"
    Region      = local.region_name
    ManagedBy   = "Terraform"
  }
}