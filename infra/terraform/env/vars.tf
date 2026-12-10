variable "env" {
  type = string
}

variable "region" {
  type    = string
  default = "eu-north-1"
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

variable "sg_roles" {
  type = list(string)
}

variable "sg_rules" {
  type = map(object({
    sg          = string
    port        = number
    protocol    = string
    description = string
    cidr        = optional(string)
    source_sg   = optional(string)
  }))
}

variable "instances" {
  type = map(object({
    count  = number
    ami    = string
    type   = string
    subnet = string
    spot   = bool
  }))
}

variable "enable_auto_stop" {
  type    = bool
  default = false
}

variable "stop_cron" {
  type    = string
  default = "cron(59 21 * * ? *)" #UTC, winter in Kyiv +2
}