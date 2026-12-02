module "network" {
  source = "../../modules/network"

  name_prefix        = "d53-dev"
  vpc_cidr           = "10.10.0.0/16"
  az                 = "eu-north-1a"
  public_subnet_cidr = "10.10.1.0/24"
  app_subnet_cidr    = "10.10.2.0/24"
  db_subnet_cidr     = "10.10.3.0/24"
}

output "network" {
  value = module.network
}