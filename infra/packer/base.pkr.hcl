
source "amazon-ebs" "base" {
  ami_name      = "d53-base-${local.build_ts}"
  region        = var.region
  instance_type = var.instance_type
  ssh_username = "ubuntu"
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
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"]
  }

  tags = merge(local.common_tags, {
    Name = "d53-base"
    Role = "base"
  })
}

build {
  sources = ["source.amazon-ebs.base"]
  name    = "base"

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command  = "sudo env {{ .Vars }} bash '{{ .Path }}'"
    environment_vars = [
      "ANSIBLE_PUBKEY=${trimspace(file(var.ansible_pubkey_file))}",
    ]
    scripts = [
      "scripts/01-update-system.sh",
      "scripts/02-install-tools.sh",
      "scripts/03-install-aws-cli.sh",
      "scripts/04-install-consul.sh",
      "scripts/05-install-ssm-agent.sh",
      "scripts/12-add_user_ansible.sh",
      "scripts/13-add-datadog-agent.sh",
      "scripts/07-cleanup.sh"
    ]
  }
}
