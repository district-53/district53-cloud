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