locals {
  app_name   = "longhorn"
  chart_name = local.app_name
  helm_repo  = "https://charts.longhorn.io"

  labels = {
    app                                  = local.app_name
    "app.kubernetes.io/name"             = local.app_name
    "app.kubernetes.io/managed-by"       = "terraform"
    "app.kubernetes.io/owner"            = var.owner
    "pod-security.kubernetes.io/enforce" = "privileged"
    "pod-security.kubernetes.io/audit"   = "privileged"
    "pod-security.kubernetes.io/warn"    = "privileged"
  }

  longhorn_domain     = "${local.app_name}.${var.domain}"
  longhorn_ui_service = "${local.app_name}-frontend"
  longhorn_ui_port    = 8000

  values = [
    yamlencode({
      crds = {
        install = true
        keep    = false
      }
    })
  ]
}

resource "kubernetes_namespace_v1" "longhorn_ns" {
  metadata {
    name   = "${local.app_name}-system"
    labels = local.labels
  }
}

resource "helm_release" "longhorn" {
  atomic            = true
  chart             = local.chart_name
  cleanup_on_fail   = true
  create_namespace  = false
  dependency_update = true
  force_update      = true
  name              = local.app_name
  namespace         = kubernetes_namespace_v1.longhorn_ns.metadata.0.name
  repository        = local.helm_repo
  values            = local.values
  version           = var.chart_version
  timeout           = var.timeout
}