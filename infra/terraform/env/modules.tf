module "network" {
  source = "../modules/network"

  name_prefix        = "d53-${var.env}"
  vpc_cidr           = var.vpc_cidr
  az                 = var.az
  public_subnet_cidr = var.public_subnet_cidr
  app_subnet_cidr    = var.app_subnet_cidr
  db_subnet_cidr     = var.db_subnet_cidr
}

module "security" {
  source = "../modules/security"

  name_prefix = "d53-${var.env}"
  vpc_id      = module.network.vpc_id
  vpc_cidr    = module.network.vpc_cidr
  roles       = var.sg_roles
  rules       = var.sg_rules
}