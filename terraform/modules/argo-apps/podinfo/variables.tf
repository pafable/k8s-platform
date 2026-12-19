variable "owner" {
  description = "App owner"
  type        = string
  default     = "devops"
}

variable "chart_version" {
  description = "podinfo helm version"
  type        = string
  default     = "6.17.0"
}

variable "helm_repo" {
  description = "Helm repo"
  type        = string
  default     = "oci://ghcr.io/stefanprodan/charts"
}

variable "replicas" {
  description = "Number of replicas for the podinfo deployment"
  type        = number
  default     = 1
}