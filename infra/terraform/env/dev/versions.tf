terraform {
  required_version = ">= 1.15.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.70.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
  default_tags {
    tags = {
      Project   = "district53"
      Env       = "dev"
      ManagedBy = "terraform"
      Repo      = "district53-cloud"
    }
  }
}