data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "tf_state" {
    bucket = "d53-tfstate-${data.aws_caller_identity.current.account_id}"
    lifecycle {
        prevent_destroy = true
    }
}

resource "aws_s3_bucket_versioning" "tf_state" {
    bucket = aws_s3_bucket.tf_state.id
    versioning_configuration {
        status = "Enabled"
    }
}

output "state_bucket" {
  value = aws_s3_bucket.tf_state.bucket
}