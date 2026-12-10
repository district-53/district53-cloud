locals {
  name_prefix = "d53-${var.env}"
  roles       = keys(var.instances)

  # Rules every role gets: SSH from Jenkins (Ansible) and Consul gossip inside the VPC
  common_sg_rules = merge([
    for role in local.roles : {
      "${role}_ssh"        = { sg = role, port = 22, protocol = "tcp", cidr = var.jenkins_cidr, description = "SSH from Jenkins (Ansible)" }
      "${role}_gossip_tcp" = { sg = role, port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
      "${role}_gossip_udp" = { sg = role, port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
    }
  ]...)
}

module "network" {
  source = "../modules/network"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  az                 = var.az
  public_subnet_cidr = var.public_subnet_cidr
  app_subnet_cidr    = var.app_subnet_cidr
  db_subnet_cidr     = var.db_subnet_cidr
}

module "security" {
  source = "../modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
  vpc_cidr    = module.network.vpc_cidr
  roles       = local.roles
  rules       = merge(local.common_sg_rules, var.sg_rules)
}

module "pictures_bucket" {
  source = "../modules/s3_bucket"

  name          = "district53-${var.env}-pictures-bucket"
  force_destroy = true
}