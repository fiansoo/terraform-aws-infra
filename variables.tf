variable "aws_region" {
  description = "AWS region where the infrastructure is deployed"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project identifier used in resource names and tags"
  type        = string
  default     = "incident-lifecycle-manager"
}

variable "name_prefix" {
  description = "Short prefix for naming VPC, subnets, and RDS subnet group"
  type        = string
  default     = "ilm-dev"
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ec2_subnet_cidr" {
  description = "IPv4 CIDR block for the EC2 subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "rds_subnet_a_cidr" {
  description = "IPv4 CIDR block for the first private RDS subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "rds_subnet_b_cidr" {
  description = "IPv4 CIDR block for the second private RDS subnet in a second AZ"
  type        = string
  default     = "10.0.3.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the application host"
  type        = string
  default     = "t3.micro"
}

variable "db_password" {
  type        = string
  description = "Deployment environment"
  sensitive   = true
}

variable "db_username" {
  type        = string
  description = "Deployment environment"
  sensitive   = true
}
