data "aws_ami" "instance" {
    most_recent = true
    owners      = var.ami_filter_owners

    filter {
        name   = "name"
        values = [var.ami_filter_name]
    }
}

resource "aws_instance" "instance" {
    ami                    = data.aws_ami.instance.id
    instance_type          = var.instance_type
    subnet_id              = var.subnet_id
    vpc_security_group_ids = var.security_group_ids
    iam_instance_profile   = var.iam_instance_profile

    metadata_options {
        http_endpoint = "enabled"
        http_tokens   = "required" 
    }

    root_block_device {
        encrypted = true
    }

    tags = {
        Name    = "${var.project}-${var.env}-${var.role}"
        Project = var.project
        Env     = var.env
        Role    = var.role
    }

}

