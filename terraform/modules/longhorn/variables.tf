variable "chart_version" {
  description = "longhorn helm version"
  type        = string
  default     = "1.13.0"
}

variable "app_repo" {
  description = "longhorn app repo"
  type        = string
  default     = "https://github.com/pafable/k8s-platform.git"
}

variable "domain" {
  description = "Domain"
  type        = string
  default     = "home.pafable.com"
}

variable "gateway_class_name" {
  description = "Gateway class name"
  type        = string
  default     = "door-istio"
}

variable "ou" {
  description = "The organizational unit"
  type        = string
  default     = "devops"
}

variable "owner" {
  description = "The owner of the resources"
  type        = string
  default     = "devops"
}

variable "timeout" {
  description = "Timeout for helm chart"
  type        = number
  default     = 600
}