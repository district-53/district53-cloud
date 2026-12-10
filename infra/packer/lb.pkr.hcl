build {
  name = "db"

  source "source.amazon-ebs.d53" {
    ami_name = "d53-db-${local.build_ts}"
    tags     = merge(local.tags, { Name = "d53-db", Role = "db" })

    source_ami_filter {
      filters     = { name = "d53-base-*" }
      owners      = ["self"]
      most_recent = true
    }
  }

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command = "sudo env {{ .Vars }} bash '{{ .Path }}'"
    scripts = [
      "scripts/roles/db.sh",
      "scripts/99-cleanup.sh",
    ]
  }
}