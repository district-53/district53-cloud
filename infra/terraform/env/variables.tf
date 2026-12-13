variable "env" {
  type        = string
  description = "Environment name, the same as the workspace"
}

variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "mgmt_region" {
  type        = string
  description = "Region of Jenkins and the mgmt VPC"
  default     = "eu-central-1"
}

variable "az" {
  type    = string
  default = "eu-north-1a"
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "app_subnet_cidr" {
  type = string
}

variable "db_subnet_cidr" {
  type = string
}

variable "jenkins_cidr" {
  type        = string
  description = "Subnet of Jenkins in the mgmt VPC"
  default     = "10.0.2.0/24"
}

variable "sg_rules" {
  type = map(object({
    sg          = string
    port        = number
    protocol    = string
    description = string
    cidr        = optional(string) # a CIDR, or "vpc" for this VPC
    source_sg   = optional(string) # or another role's security group
  }))
  description = "Extra inbound rules"
}

variable "instances" {
  type = map(object({
    count  = number
    ami    = string
    type   = string
    subnet = string # public, app or db
    spot   = bool
    backup = optional(bool, false)
  }))
  description = "Servers by role"
}

variable "domain" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}
