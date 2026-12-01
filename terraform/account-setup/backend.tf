terraform{
  backend "s3" {
    bucket         = "d53-tfstate-075818202925"
    key            = "account-setup/terraform.tfstate"
    region         = "eu-north-1"
    encrypt        = true
    use_lockfile   = true
  }
}