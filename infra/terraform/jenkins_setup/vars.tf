variable "region" {
  type        = string
  description = "Region for Jenkins and the mgmt network"
  default     = "eu-central-1"
}

variable "az" {
  type    = string
  default = "eu-central-1a"
}