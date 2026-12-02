terraform{
  backend "s3" {
    bucket         = "d53-tfstate-997969683865"
    key            = "account-setup/terraform.tfstate"
    region         = "eu-north-1"
    encrypt        = true
    use_lockfile   = true
  }
}