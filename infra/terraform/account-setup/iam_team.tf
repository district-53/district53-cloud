resource "aws_iam_user" "team" {
  for_each = var.team

  name = each.key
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

resource "aws_iam_group" "engineers" {
  name = "engineers"
}

resource "aws_iam_group" "admins" {
  name = "admins"
}

resource "aws_iam_group_policy_attachment" "engineers" {
  for_each = toset([
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
    "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess",
    "arn:aws:iam::aws:policy/IAMUserChangePassword",
  ])

  group      = aws_iam_group.engineers.name
  policy_arn = each.value
}


resource "aws_iam_group_policy_attachment" "admins" {
  group      = aws_iam_group.admins.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_user_group_membership" "team" {
  for_each = var.team

  user       = aws_iam_user.team[each.key].name
  groups     = each.value
  depends_on = [aws_iam_group.engineers, aws_iam_group.admins]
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
  name               = "d53-jenkins"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_instance_profile" "jenkins" {
  name = "d53-jenkins"
  role = aws_iam_role.jenkins.name
}


resource "aws_iam_role_policy_attachment" "jenkins" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
    "arn:aws:iam::aws:policy/IAMFullAccess",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
  ])

  role       = aws_iam_role.jenkins.name
  policy_arn = each.value
}


resource "aws_iam_group_policy" "engineers_ssm" {
  name  = "ssm-sessions"
  group = aws_iam_group.engineers.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ssm:StartSession", "ssm:TerminateSession"]
      Resource = "*"
    }]
  })
}

resource "aws_iam_group_policy" "engineers_tf_lock" {
  name  = "terraform-state-lock"
  group = aws_iam_group.engineers.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:DeleteObject"]
      Resource = "arn:aws:s3:::d53-tfstate-997969683865/*.tflock"
    }]
  })
}
