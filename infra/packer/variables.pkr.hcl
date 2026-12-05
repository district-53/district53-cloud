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

variable "build_subnet_name" {
  description = "Subnet where the temporary build instance runs"
  type        = string
  default     = "d53-mgmt-app"
}

variable "build_ssh_cidr" {
  description = "Only in Jenkins subnet may SSH into the build instance"
  type        = string
  default     = "10.0.2.0/24" # the Jenkins subnet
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
