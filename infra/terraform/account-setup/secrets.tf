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