build {
  name = "app"

  source "source.amazon-ebs.d53" {
    ami_name = "d53-app-${local.build_ts}"
    tags     = merge(local.tags, { Name = "d53-app", Role = "app" })

    source_ami_filter {
      filters     = { name = "d53-base-*" }
      owners      = ["self"]
      most_recent = true
    }
  }
  
  source_ami_filter {
    filters = {
      name = "d53-base-*"
    }
    owners      = ["self"]
    most_recent = true
  }

  provisioner "shell" {
    inline = ["cloud-init status --wait"]
  }

  provisioner "shell" {
    execute_command = "sudo env {{ .Vars }} bash '{{ .Path }}'"
    scripts = [
      "scripts/roles/app.sh",
      "scripts/99-cleanup.sh",
    ]
  }
}