terraform {
  backend "s3" {
    bucket       = "d53-tfstate-997969683865"
    key          = "env/dev/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}