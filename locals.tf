locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  ecr_repositories = toset([
    "incident-backend",
    "incident-frontend",
    "incident-grafana",
    "incident-migrate",
    "incident-postgres",
    "incident-postgres-backup",
    "incident-postgres-exporter",
    "incident-vault",
    "incident-waf",
  ])
}
