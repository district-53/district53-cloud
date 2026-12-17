#ECR repository name
variable "name" {
  type = string
}

#IMMUTABLE = an existing tag cannot be overwritten
variable "image_tag_mutability" {
  type    = string
  default = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

#scan image for vulnerabilities after push
variable "scan_on_push" {
  type    = bool
  default = true
}

#KMS key ARN; null = default AES256
variable "kms_key_arn" {
  type    = string
  default = null
}

#allow terraform destroy to delete a repo that still has images
variable "force_delete" {
  type    = bool
  default = false
}

#how many latest images to keep; older ones are deleted
variable "keep_last_images" {
  type    = number
  default = 30

  validation {
    condition     = var.keep_last_images >= 1
    error_message = "keep_last_images must be >= 1."
  }
}

#untagged images are deleted after this many days
variable "untagged_expire_days" {
  type    = number
  default = 7
}

#release tag prefixes (e.g. ["v", "release-"]); [] = rule disabled
variable "protected_tag_prefixes" {
  type    = list(string)
  default = []
}

#how many release images (matching protected_tag_prefixes) to keep
variable "keep_protected_images" {
  type    = number
  default = 10
}

#optional: ARNs (other accounts) allowed to pull via repository policy
variable "pull_principal_arns" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}