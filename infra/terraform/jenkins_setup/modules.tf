module "mgmt_network" {
  source = "../modules/network"

  name_prefix        = "d53-mgmt"
  vpc_cidr           = "10.0.0.0/16"
  az                 = "eu-north-1a"
  public_subnet_cidr = "10.0.1.0/24"
  app_subnet_cidr    = "10.0.2.0/24"
  db_subnet_cidr     = "10.0.3.0/24"
}