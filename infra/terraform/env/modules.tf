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

module "instance" {
  source   = "../modules/instance"
  for_each = var.instances

  name_prefix    = "d53-${var.env}"
  role           = each.key
  instance_count = each.value.count
  ami_name       = each.value.ami
  instance_type  = each.value.type
  spot           = each.value.spot
  subnet_id = {
    public = module.network.public_subnet_id
    app    = module.network.app_subnet_id
    db     = module.network.db_subnet_id
  }[each.value.subnet]
  security_group_ids   = [module.security.sg_ids[each.key]]
  iam_instance_profile = aws_iam_instance_profile.ec2.name
}

module "ec2_scheduler" {
  source = "../modules/ec2-scheduler"

  name_prefix      = "d53-mgmt"
  enable_auto_stop = var.enable_auto_stop
  stop_cron        = var.stop_cron
}