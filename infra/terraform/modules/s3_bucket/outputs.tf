
output "arn" {
  value = aws_s3_bucket.this.arn
}
env/modules.tf  додай в кінці

module "pictures_bucket" {
  source = "../modules/s3_bucket"

  name          = "district53-${var.env}-pictures-bucket"
  force_destroy = true
}

