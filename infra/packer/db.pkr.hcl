source "amazon-ebs" "db" {
  region        = var.region
  instance_type = var.instance_type
  ssh_username  = "ubuntu"

  source_ami_filter {
    filters = {
      name = "d53-base-*"
    }
    owners      = ["self"]
    most_recent = true
  }

  ami_name = "d53-db-${local.build_ts}"

  tags = merge(local.common_tags, {
    Name = "d53-db"
    Role = "db"
  })
}

build {
  name    = "db"
  sources = ["source.amazon-ebs.db"]

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command = "sudo -E bash '{{ .Path }}'"
    scripts = [
      "scripts/11-db-setup.sh",
      "scripts/07-cleanup.sh",
    ]
  }
}
