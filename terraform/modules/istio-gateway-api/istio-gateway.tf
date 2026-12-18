locals {
  app_name = "istio"

  labels = {
    "app.kubernetes.io/name"       = local.app_name
    "app.kubernetes.io/managed-by" = "terraform"
    "app.kubernetes.io/owner"      = var.owner
  }

  values = [
    yamlencode({
      # These are needed to allow gateways to be created in each namespace.
      gateways = {
        seccompProfile = {
          type = "RuntimeDefault"
        }
      }

      pilot = {
        seccompProfile = {
          type = "RuntimeDefault"
        }
      }
    })
  ]
}

resource "kubernetes_namespace_v1" "istio_gw_ns" {
  metadata {
    name   = "${local.app_name}-system"
    labels = local.labels
  }
}

resource "helm_release" "istio_base" {
  atomic            = true
  chart             = var.base_chart_name
  create_namespace  = false
  dependency_update = true
  name              = "${local.app_name}-base"
  namespace         = kubernetes_namespace_v1.istio_gw_ns.metadata[0].name
  repository        = var.app_repo
  version           = var.istio_helm_chart_version
}

resource "helm_release" "istiod" {
  atomic            = true
  chart             = var.istiod_chart_name
  cleanup_on_fail   = true
  create_namespace  = false
  dependency_update = true
  name              = "${local.app_name}-istiod"
  namespace         = kubernetes_namespace_v1.istio_gw_ns.metadata[0].name
  repository        = var.app_repo
  values            = local.values
  version           = var.istio_helm_chart_version
}