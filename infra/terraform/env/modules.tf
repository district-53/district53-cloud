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
    
module "lb" {
  source = "../modules/instance"

  project              = var.project
  env                  = var.env
  role                 = "lb"
  ami_filter_name      = var.lb_ami_filter_name
  ami_filter_owners    = var.ami_filter_owners
  instance_type        = var.lb_instance_type
  subnet_id            = module.network.public_subnet_id
  security_group_ids   = var.lb_security_group_ids
  iam_instance_profile = aws_iam_instance_profile.node.name
}



module "db" {
  source = "../modules/instance"

  project              = var.project
  env                  = var.env
  role                 = "db"
  ami_filter_name      = var.db_ami_filter_name
  ami_filter_owners    = var.ami_filter_owners
  instance_type        = var.db_instance_type
  subnet_id            = module.network.db_subnet_id
  security_group_ids   = var.db_security_group_ids
  iam_instance_profile = aws_iam_instance_profile.node.name
}


module "app" {
  count  = 2
  source = "../modules/instance"

  project              = var.project
  env                  = var.env
  role                 = "app"
  ami_filter_name      = var.app_ami_filter_name
  ami_filter_owners    = var.ami_filter_owners
  instance_type        = var.app_instance_type
  subnet_id            = module.network.app_subnet_id
  security_group_ids   = var.app_security_group_ids
  iam_instance_profile = aws_iam_instance_profile.node.name
}


module "consul" {
  count  = 3
  source = "../modules/instance"

  project              = var.project
  env                  = var.env
  role                 = "consul"
  ami_filter_name      = var.consul_ami_filter_name
  ami_filter_owners    = var.ami_filter_owners
  instance_type        = var.consul_instance_type
  subnet_id            = module.network.app_subnet_id
  security_group_ids   = var.consul_security_group_ids
  iam_instance_profile = aws_iam_instance_profile.node.name
}
