variable "name_prefix" {
  type        = string
}

variable "enable_auto_stop" {
  type        = bool
  default     = true
}

variable "stop_cron" {
  type        = string
  default     = "cron(59 21 * * ? *)"
}

variable "schedule_tag_key" {
  type    = string
  default = "AutoStop"
}

variable "schedule_tag_value" {
  type    = string
  default = "true"
}

variable "filter_by_name_prefix" {
  type        = bool
  default     = false
}