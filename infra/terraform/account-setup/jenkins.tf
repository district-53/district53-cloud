data "aws_subnet" "app" {
  filter {
    name   = "tag:Name"
    values = ["d53-dev-app"]
  }
}

data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_security_group" "jenkins" {
  name        = "d53-jenkins"
  description = "Only SSM"
  vpc_id      = data.aws_subnet.app.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "d53-jenkins" }
}

resource "aws_instance" "jenkins" {
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "c7i-flex.large"
  subnet_id              = data.aws_subnet.app.id
  vpc_security_group_ids = [aws_security_group.jenkins.id]
  iam_instance_profile   = aws_iam_instance_profile.jenkins.name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "d53-jenkins"
    Role = "jenkins"
  }
}

output "jenkins_instance_id" {
  value = aws_instance.jenkins.id
}