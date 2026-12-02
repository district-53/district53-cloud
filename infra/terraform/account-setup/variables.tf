variable "team" {
  default = {
    "pavlo"     = ["engineers", "admins"]
    "volodymyr" = ["engineers", "admins"]
    "mariia"    = ["engineers"]
    "andrii"    = ["engineers"]
    "ivanna"    = ["engineers"]
  }
}

variable "group_policies" {
  type = map(list(string))
  default = {
    "engineers" = [
      "arn:aws:iam::aws:policy/ReadOnlyAccess",
      "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess",
    ]
    "admins" = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  }
}

variable "region" {
  type    = string
  default = "eu-north-1"
}
