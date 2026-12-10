build {
  name = "base"

  source "source.amazon-ebs.d53" {
    ami_name = "d53-base-${local.build_ts}"
  
  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"]
  }

  tags = merge(local.tags, {
    Name = "d53-base"
    Role = "base"
  })
}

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
      "scripts/06-add-ansible-user.sh",
      "scripts/07-install-datadog-agent.sh",
      "scripts/99-cleanup.sh",
    ]
  }
}
