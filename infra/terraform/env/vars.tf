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

variable "project" {
  type = string
}

variable "ami_filter_owners" {
  type = list(string)
}



#lb

variable "lb_ami_filter_name" {
  type = string
}

variable "lb_instance_type" {
  type = string
}

variable "lb_security_group_ids" {
  type = list(string)
}

variable "lb_iam_instance_profile" {
  type = string
}


#db

variable "db_ami_filter_name" {
  type = string
}

variable "db_instance_type" {
  type = string
}

variable "db_security_group_ids" {
  type = list(string)
}

variable "db_iam_instance_profile" {
  type = string
}


#app

variable "app_ami_filter_name" {
  type = string
}

variable "app_instance_type" {
  type = string
}

variable "app_security_group_ids" {
  type = list(string)
}

variable "app_iam_instance_profile" {
  type = string
}



#consul

variable "consul_ami_filter_name" {
  type = string
}

variable "consul_instance_type" {
  type = string
}

variable "consul_security_group_ids" {
  type = list(string)
}

variable "consul_iam_instance_profile" {
  type = string
}
