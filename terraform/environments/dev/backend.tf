terraform {
  backend "s3" {
    bucket       = "aws-cloud-operations-platform-terraform-state-859816906510"
    key          = "aws-cloud-operations-platform/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
