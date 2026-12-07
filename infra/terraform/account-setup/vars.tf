variable "team" {
  type = map(list(string))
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
  type    = list(string)
  default = ["dev"]
}