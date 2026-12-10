output "lb_public_ip" {
  value = aws_eip.lb.public_ip
}

output "pictures_bucket_arn" {
  value = module.pictures_bucket.arn
}