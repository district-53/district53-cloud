variable "team" {
  description = "IAM user name => groups (engineers, admins)"
  type        = map(list(string))
  default = {
    "pavlo"     = ["engineers", "admins"]
    "volodymyr" = ["engineers", "admins"]
    "mariia"    = ["engineers"]
    "andrii"    = ["engineers"]
    "ivanna"    = ["engineers"]
  }
}

variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "budget_emails" {
  type    = list(string)
  default = ["lpd300637@gmail.com"]
}

variable "envs" {
  description = "A d53/<env>/app secret is created for each"
  type        = list(string)
  default     = ["dev"]
}

#ECR
variable "ecr_repositories" {
  type = map(list(string))
  default = {
    masons     = ["backend", "frontend"] 
    district53 = []                      
  }
}

variable "ecr_image_tag_mutability" {
  type    = string
  default = "IMMUTABLE"
}

variable "ecr_keep_last_images" {
  type    = number
  default = 30
}

variable "ecr_untagged_expire_days" {
  type    = number
  default = 7
}

variable "ecr_protected_tag_prefixes" {
  type    = list(string)
  default = []
}

variable "ecr_keep_protected_images" {
  type    = number
  default = 10
}