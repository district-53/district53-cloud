variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "ansible_pubkey_file" {
  type    = string
  default = "keys/ansible.pub"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "git_commit" {
  type    = string
  default = "unknown"
}

locals {
  build_ts   = formatdate("YYYYMMDD-hhmm", timestamp())
  build_date = formatdate("YYYY-MM-DD", timestamp())

  common_tags = {
    Project     = "district53"
    ManagedBy   = "Packer"
    Environment  = var.environment
    "Build Date" = local.build_date
    "Git Commit" = var.git_commit
  }
}
