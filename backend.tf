terraform {
  backend "s3" {
    bucket       = "aws-s3-state-bucket-123"
    key          = "dev/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true
    encrypt      = true
  }
}
