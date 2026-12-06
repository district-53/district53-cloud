output "ids" {
  value = aws_instance.instance[*].id
}
