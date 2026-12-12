module "servers" {
  source   = "../modules/instance"
  for_each = var.instances

  name_prefix    = local.name_prefix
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
  backup               = each.value.backup
}

moved {
  from = module.instance
  to   = module.servers
}
