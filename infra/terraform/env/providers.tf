locals {
  tags = {
    Project   = "district53"
    Env       = var.env
    ManagedBy = "terraform"
    Repo      = "district53-cloud"
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = local.tags
  }
}

# Jenkins and the mgmt VPC (see jenkins_setup), for the peering
provider "aws" {
  alias  = "mgmt"
  region = var.mgmt_region
  default_tags {
    tags = local.tags
  }
}

provider "cloudflare" {}