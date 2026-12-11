source "amazon-ebs" "d53" {
  region        = var.region
  instance_type = var.instance_type
  ssh_username  = "ubuntu"

  subnet_filter {
    filters = {
      "tag:Name" = var.build_subnet_name
    }
  }
  associate_public_ip_address           = false
  ssh_interface                         = "private_ip"
  temporary_security_group_source_cidrs = [var.build_ssh_cidr]
  spot_price = "auto"
}
