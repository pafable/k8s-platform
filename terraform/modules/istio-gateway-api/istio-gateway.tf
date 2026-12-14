locals {
  app_name = "istio"

  labels = {
    "app.kubernetes.io/name"       = local.app_name
    "app.kubernetes.io/managed-by" = "terraform"
    "app.kubernetes.io/owner"      = var.owner
  }

  values = [
    yamlencode({
      gateways = {
        secommpProfile = {
          type = "RuntimeDefault"
        }
      }

      pilot = {
        seccompProfile = {
          type = "RuntimeDefault"
        }
      }

      global = {
        proxy = {
          seccompProfile = "RuntimeDefault"
        }
      }
    })
  ]
}

# resource "kubernetes_namespace_v1" "istio_gw_ns" {
#   metadata {
#     name   = "${local.app_name}-system"
#     labels = local.labels
#   }
# }

resource "helm_release" "istio_base" {
  chart             = var.base_chart_name
  create_namespace  = true
  dependency_update = true
  name              = "${local.app_name}-base"
  namespace         = "${local.app_name}-system"
  repository        = var.app_repo
  version           = var.istio_helm_chart_version
}

resource "helm_release" "istiod" {
  atomic            = true
  chart             = var.istiod_chart_name
  cleanup_on_fail   = true
  create_namespace  = true
  dependency_update = true
  name              = "${local.app_name}-istiod"
  namespace         = "${local.app_name}-system"
  repository        = var.app_repo
  values            = local.values
  version           = var.istio_helm_chart_version
}