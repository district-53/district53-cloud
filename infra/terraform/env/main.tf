terraform {
  required_version = ">= 1.15.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.70.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket               = "d53-tfstate-997969683865"
    key                  = "terraform.tfstate"
    workspace_key_prefix = "env"
    region               = "eu-north-1"
    encrypt              = true
    use_lockfile         = true
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = "district53"
      Env       = var.env
      ManagedBy = "terraform"
      Repo      = "district53-cloud"
    }
  }
}

provider "aws" {
  alias  = "mgmt"
  region = var.mgmt_region
  default_tags {
    tags = {
      Project   = "district53"
      Env       = var.env
      ManagedBy = "terraform"
      Repo      = "district53-cloud"
    }
  }
}

provider "cloudflare" {}