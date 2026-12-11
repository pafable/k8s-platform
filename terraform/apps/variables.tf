variable "config_path" {
  description = "Kubernetes config path"
  type        = string
}

variable "config_context" {
  description = "Kubernetes config context"
  type        = string
  default     = "default"
}

variable "domain" {
  description = "Domain"
  type        = string
  default     = "home.pafable.com"
}