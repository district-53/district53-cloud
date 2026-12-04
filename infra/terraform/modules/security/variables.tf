variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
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