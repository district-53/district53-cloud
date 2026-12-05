source "amazon-ebs" "lb" {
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

  ami_name = "d53-lb-${local.build_ts}"

  tags = merge(local.common_tags, {
    Name = "d53-lb"
    Role = "lb"
  })
}

build {
  name    = "lb"
  sources = ["source.amazon-ebs.lb"]

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command = "sudo -E bash '{{ .Path }}'"
    scripts = [
      "scripts/08-lb-setup.sh",
      "scripts/07-cleanup.sh",
    ]
  }
}
