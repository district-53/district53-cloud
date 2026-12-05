source "amazon-ebs" "app" {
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
  
  source_ami_filter {
    filters = {
      name = "d53-base-*"
    }
    owners      = ["self"]
    most_recent = true
  }

  ami_name = "d53-app-${local.build_ts}"

  tags = merge(local.common_tags, {
    Name = "d53-app"
    Role = "app"
  })
}

build {
  name    = "app"
  sources = ["source.amazon-ebs.app"]

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command = "sudo -E bash '{{ .Path }}'"
    scripts = [
      "scripts/10-app-setup.sh",
      "scripts/07-cleanup.sh",
    ]
  }
}
