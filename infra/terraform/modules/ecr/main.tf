resource "aws_ecr_repository" "this" {
  name                 = var.name
  image_tag_mutability = var.image_tag_mutability
  force_delete         = var.force_delete

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = var.kms_key_arn == null ? "AES256" : "KMS"
    kms_key         = var.kms_key_arn
  }

  tags = var.tags
}

# automatically removing old images, action = rulePriority  (n << more higher priority)

locals {
  protected_rule = [
    for _ in [1] : {
      rulePriority = 1
      description  = "Keep last ${var.keep_protected_images} release images"
      selection = {
        tagStatus     = "tagged"
        tagPrefixList = var.protected_tag_prefixes
        countType     = "imageCountMoreThan"
        countNumber   = var.keep_protected_images
      }
      action = { type = "expire" }
    } if length(var.protected_tag_prefixes) > 0
  ]

  untagged_rule = [{
    rulePriority = 10
    description  = "Expire untagged images older than ${var.untagged_expire_days} days"
    selection = {
      tagStatus   = "untagged"
      countType   = "sinceImagePushed"
      countUnit   = "days"
      countNumber = var.untagged_expire_days
    }
    action = { type = "expire" }
  }]

  # tagStatus depends for rulePriority
  keep_last_rule = [{
    rulePriority = 100
    description  = "Keep only last ${var.keep_last_images} images"
    selection = {
      tagStatus   = "any"
      countType   = "imageCountMoreThan"
      countNumber = var.keep_last_images
    }
    action = { type = "expire" }
  }]
}

resource "aws_ecr_lifecycle_policy" "this" {
  repository = aws_ecr_repository.this.name

  policy = jsonencode({
    rules = concat(local.protected_rule, local.untagged_rule, local.keep_last_rule)
  })
}


data "aws_iam_policy_document" "pull" {
  count = length(var.pull_principal_arns) > 0 ? 1 : 0

  statement {
    sid    = "AllowPull"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = var.pull_principal_arns
    }

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]
  }
}

resource "aws_ecr_repository_policy" "this" {
  count = length(var.pull_principal_arns) > 0 ? 1 : 0

  repository = aws_ecr_repository.this.name
  policy     = data.aws_iam_policy_document.pull[0].json
}