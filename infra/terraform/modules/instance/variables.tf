variable "project" {
    type = string
}

variable "env" {
    type = string
}

variable "role" {
  type = string
}


variable "ami_filter_name" {
    type = string
}

variable "ami_filter_owners" {
    type = list(string)
}

variable "instance_type" {
    type = string
}

variable "subnet_id" {
    type = string
}

variable "security_group_ids" {
    type = list(string)
}

variable "iam_instance_profile" {
    type = string
}



