terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_iam_user" "team" {
  for_each = var.team

  name = each.key
  path = "/"
}

resource "aws_iam_user_login_profile" "team" {
  for_each = var.team

  user                    = aws_iam_user.team[each.key].name
  password_reset_required = true

  lifecycle {
    ignore_changes = [
      password_length,
      password_reset_required,
      pgp_key,
    ]
  }
}

resource "aws_iam_group" "team" {
  for_each = var.group_policies

  name = each.key
  path = "/"
}

resource "aws_iam_group_policy_attachment" "managed" {
  for_each = var.group_policies

  group      = aws_iam_group.team[each.key].name
  policy_arn = each.value
}

resource "aws_iam_group_policy_attachment" "change_password" {
  for_each = aws_iam_group.team

  group      = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_group_membership" "team" {
  for_each = var.team

  user   = aws_iam_user.team[each.key].name
  groups = [for g in each.value : aws_iam_group.team[g].name]
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "jenkins" {
  name               = "district53-jenkins"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_instance_profile" "jenkins" {
  name = "district53-jenkins"
  role = aws_iam_role.jenkins.name
}

resource "aws_iam_role_policy_attachment" "jenkins" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
    "arn:aws:iam::aws:policy/IAMFullAccess",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
  ])

  role       = aws_iam_role.jenkins.name
  policy_arn = each.value
}
