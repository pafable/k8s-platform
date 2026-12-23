variable "owner" {
  description = "App owner"
  type        = string
  default     = "devops"
}

variable "chart_version" {
  description = "loki helm chart version"
  type        = string
  default     = "22.6.0"
}

variable "components_path" {
  description = "Components path"
  type        = string
  default     = "charts/certs-and-gateway"
}

variable "components_repo" {
  description = "Components repo"
  type        = string
  default     = "https://github.com/pafable/k8s-platform"
}

variable "components_revision" {
  description = "Components revision"
  type        = string
  default     = "loki"
}

variable "cluster_issuer" {
  description = "cluster issuer"
  type        = string
  default     = "self-signed-ca-cluster-issuer"
}

variable "domain" {
  description = "App domain"
  type        = string
  default     = "home.pafable.com"
}

variable "gateway_class" {
  description = "Gateway class"
  type        = string
  default     = "door-istio"
}

variable "helm_repo" {
  description = "Helm repo"
  type        = string
  default     = "https://grafana-community.github.io/helm-charts"
}

variable "http_port" {
  description = "Port to open"
  type        = number
  default     = 3100
}

variable "namespace" {
  description = "kubernetes namespace"
  type = string
  default = null
}

variable "project" {
  description = "Argo project"
  type        = string
  default     = "monitoring"
}

variable "replicas" {
  description = "Number of replicas for the podinfo deployment"
  type        = number
  default     = 1
}

variable "storage_class" {
  description = "Storage class"
  type        = string
  default     = "longhorn"
}