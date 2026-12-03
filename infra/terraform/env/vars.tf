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