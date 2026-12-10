variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "instance_type" {
  type    = string
  description = "Type of the temporary build instance"
  default = "t3.small"
}

variable "ansible_pubkey_file" {
  type    = string
  description = "Path to the public key for Ansible SSH access"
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
  default     = "d53-dev-app"
}

variable "build_ssh_cidr" {
  description = "Only in Jenkins subnet may SSH into the build instance"
  type        = string
  default     = "10.0.2.0/24" # the Jenkins subnet
}

locals {
  build_ts   = formatdate("YYYYMMDD-hhmm", timestamp())

  common_tags = {
    Project     = "district53"
    Env         = var.environment
    ManagedBy   = "packer"
    BuildDate   = formatdate("YYYY-MM-DD", timestamp())
    GitCommit   = var.git_commit
  }
}
