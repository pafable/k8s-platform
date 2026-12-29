variable "owner" {
  description = "App owner"
  type        = string
  default     = "devops"
}

variable "chart_version" {
  description = "Podinfo helm version"
  type        = string
  default     = "6.17.0"
}

variable "components_repo" {
  description = "Components repo"
  type        = string
  default     = "https://github.com/pafable/k8s-platform"
}

variable "components_path" {
  description = "Components path"
  type        = string
  default     = "charts/certs-and-gateway"
}

variable "domain" {
  description = "App domain"
  type        = string
  default     = "home.pafable.com"
}

variable "helm_repo" {
  description = "Helm repo"
  type        = string
  default     = "ghcr.io/stefanprodan/charts"
}

variable "replicas" {
  description = "Number of replicas for the podinfo deployment"
  type        = number
  default     = 1
}