data "aws_ami" "instance" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = [var.ami_name]
  }
}

resource "aws_instance" "instance" {
  count                  = var.instance_count
  ami                    = data.aws_ami.instance.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids
  iam_instance_profile   = var.iam_instance_profile

  dynamic "instance_market_options" {
    for_each = var.spot ? [1] : []
    content {
      market_type = "spot"
      spot_options {
        spot_instance_type             = "persistent"
        instance_interruption_behavior = "stop"
      }
    }
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted = true
    tags      = var.backup ? { Backup = "daily" } : null
  }

  tags = {
    Name = "${var.name_prefix}-${var.role}-${count.index + 1}"
    Role = var.role
  }

  lifecycle {
    ignore_changes = [ami]
  }
}
