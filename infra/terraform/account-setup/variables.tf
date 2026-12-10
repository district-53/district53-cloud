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