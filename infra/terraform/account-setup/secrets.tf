resource "aws_secretsmanager_secret" "jenkins" {
  name                    = "d53/jenkins"
  description             = "Admin password, Ansible SSH key, Cloudflare token"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret" "app" {
  for_each = toset(var.envs)

  name                    = "d53/${each.key}/app"
  description             = "App and Consul secrets for ${each.key}"
  recovery_window_in_days = 7
}

resource "aws_iam_role_policy" "jenkins_secrets" {
  name = "read-d53-secrets"
  role = aws_iam_role.jenkins.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "secretsmanager:GetSecretValue"
      Resource = concat(
        [aws_secretsmanager_secret.jenkins.arn],
        [for s in aws_secretsmanager_secret.app : s.arn]
      )
    }]
  })
}