locals {
  app_name = var.chart_name

  labels = {
    app                            = local.app_name
    "app.kubernetes.io/name"       = local.app_name
    "app.kubernetes.io/managed-by" = "terraform"
    "app.kubernetes.io/owner"      = var.owner
  }

  loki_domain         = "${local.app_name}.${var.domain}"
  loki_server_service = local.app_name
  loki_server_port    = 3100
}

resource "kubernetes_namespace_v1" "loki_ns" {
  metadata {
    name   = local.app_name
    labels = local.labels
  }
}

resource "helm_release" "loki" {
  atomic            = true
  chart             = var.chart_name
  cleanup_on_fail   = true
  create_namespace  = false
  dependency_update = true
  force_update      = true
  name              = local.app_name
  namespace         = kubernetes_namespace_v1.loki_ns.metadata.0.name
  repository        = var.helm_repo
  values            = local.values
  version           = var.chart_version
}