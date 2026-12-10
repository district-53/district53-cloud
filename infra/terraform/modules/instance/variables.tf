variable "name_prefix" {
  type = string
}

variable "role" {
  type = string
}

variable "instance_count" {
  type = number
}

variable "ami_name" {
  type = string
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

variable "spot" {
  type    = bool
  default = false
}

variable "auto_stop" {
  type        = bool
  default     = true
}