#repo name
output "repository_name" {
  value       = aws_ecr_repository.this.name
}

#arn repo
output "repository_arn" {
  value       = aws_ecr_repository.this.arn
}

#URL for docker push/pull.
output "repository_url" {
  value       = aws_ecr_repository.this.repository_url
}