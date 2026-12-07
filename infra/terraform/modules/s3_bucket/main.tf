
resource "aws_s3_bucket" "pictures" {
    bucket        = var.name
    force_destroy = var.force_destroy
}

resource "aws_s3_bucket_versioning" "pictures" {
    bucket = aws_s3_bucket.pictures.id
    versioning_configuration {
        status = "Enabled"
    }
}

resource "aws_s3_bucket_public_access_block" "pictures" {
    bucket = aws_s3_bucket.pictures.id

    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
}

