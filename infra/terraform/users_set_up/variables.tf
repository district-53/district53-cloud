variable "team" {
  description = "IAM user names and list of IAM groups for them"
  type        = map(list(string))
  default = {
    "volodymyr" = ["read-only"]
    "mariia"    = ["read-only"]
    "pavlo"     = ["read-only"]
    "andrii"    = ["read-only"]
    "ivanna"    = ["read-only"]
  }
}

variable "group_policies" {
  description = "IAM group names and ARN policy for them"
  type        = map(string)
  default = {
    "read-only" = "arn:aws:iam::aws:policy/ReadOnlyAccess"
  }
}
