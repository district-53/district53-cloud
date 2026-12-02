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
