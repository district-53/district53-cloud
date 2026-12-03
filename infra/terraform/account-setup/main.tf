terraform {
  required_version = ">= 1.15.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.70.0"
    }
  }

  backend "s3" {
    bucket       = "d53-tfstate-997969683865"
    key          = "account-setup/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = "district53"
      ManagedBy = "terraform"
      Repo      = "district53-cloud"
    }
  }
}