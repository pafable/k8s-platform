variable "chart_version" {
  description = "loki helm chart version"
  type        = string
  default     = "22.6.0"
}

variable "app_repo" {
  description = "loki app repo"
  type        = string
  default     = "https://github.com/pafable/k8s-platform.git"
}

variable "chart_name" {
  description = "Name of the loki chart"
  type        = string
  default     = "loki"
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

variable "helm_repo" {
  description = "Helm repository for the loki chart"
  type        = string
  default     = "https://grafana-community.github.io/helm-charts"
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

variable "storage_class" {
  description = "Storage class for the loki deployment"
  type        = string
  default     = "longhorn"
}