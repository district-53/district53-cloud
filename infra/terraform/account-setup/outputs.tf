output "password" {
  value     = { for k, v in aws_iam_user_login_profile.team : k => v.password }
  sensitive = true
}

output "jenkins_instance_profile" {
  value = aws_iam_instance_profile.jenkins.name
}
