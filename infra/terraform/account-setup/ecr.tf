#ECR

locals {
  # { masons = ["backend", "frontend"] }  =>  ["masons/backend", "masons/frontend"]
  ecr_images = toset(flatten([
    for app, images in var.ecr_repositories : [
      for image in images : "${app}/${image}"
    ]
  ]))
}

#one repository image
module "ecr" {
  source   = "../modules/ecr"
  for_each = local.ecr_images

  name                 = each.key
  image_tag_mutability = var.ecr_image_tag_mutability

  keep_last_images       = var.ecr_keep_last_images
  untagged_expire_days   = var.ecr_untagged_expire_days
  protected_tag_prefixes = var.ecr_protected_tag_prefixes
  keep_protected_images  = var.ecr_keep_protected_images

  tags = {
    App     = split("/", each.key)[0]
    Service = split("/", each.key)[1]
  }
}


# import {
#   to = module.ecr["masons/backend"].aws_ecr_repository.this
#   id = "masons/backend"
# }

# import {
#   to = module.ecr["masons/frontend"].aws_ecr_repository.this
#   id = "masons/frontend"
# }

locals {
  ecr_repository_arns = [for repo in module.ecr : repo.repository_arn]
}

#Jenkins: push 
data "aws_iam_policy_document" "ecr_jenkins_push" {
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "PushPull"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeImages",
      "ecr:ListImages",
    ]
    resources = local.ecr_repository_arns
  }
}

resource "aws_iam_policy" "ecr_jenkins_push" {
  name        = "ecr-jenkins-push"
  description = "Jenkins: push/pull images to project ECR repositories"
  policy      = data.aws_iam_policy_document.ecr_jenkins_push.json
}

resource "aws_iam_role_policy_attachment" "jenkins_ecr_push" {
  role       = aws_iam_role.jenkins.name
  policy_arn = aws_iam_policy.ecr_jenkins_push.arn
}

#Team: pull only
data "aws_iam_policy_document" "ecr_pull" {
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "PullOnly"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeRepositories",
      "ecr:DescribeImages",
      "ecr:ListImages",
    ]
    resources = local.ecr_repository_arns
  }
}

resource "aws_iam_policy" "ecr_pull" {
  name        = "ecr-pull"
  description = "Read-only (pull) access to project ECR repositories"
  policy      = data.aws_iam_policy_document.ecr_pull.json
}

resource "aws_iam_group_policy_attachment" "team_ecr_pull" {
  group      = aws_iam_group.engineers.name
  policy_arn = aws_iam_policy.ecr_pull.arn
}