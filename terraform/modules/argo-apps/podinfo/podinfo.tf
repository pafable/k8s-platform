locals {
  app_name = "podinfo"

  labels = {
    app                             = local.app_name
    "app.kubernetes.io/name"        = local.app_name
    "app.kubernetes.io/managed-by"  = "argo"
    "app.kubernetes.io/deployed-by" = "terraform"
    "app.kubernetes.io/owner"       = var.owner
  }
}

resource "kubernetes_namespace_v1" "podinfo_ns" {
  metadata {
    name   = local.app_name
    labels = local.labels
  }
}

resource "kubernetes_manifest" "podinfo" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"

    metadata = {
      name      = local.app_name
      namespace = "argocd" # argo-cd namespace
      labels    = local.labels
    }

    spec = {
      project = "default"
      sources = [
        {
          repoURL        = var.helm_repo
          chart          = local.app_name
          targetRevision = var.chart_version

          helm = {
            releaseName = local.app_name

            values = yamlencode({
              replicaCount = var.replicas

              podSecurityContext = {
                runAsNonRoot = true
                runAsUser    = 10001
                runAsGroup   = 10001
                fsGroup      = 10001
                seccompProfile = {
                  type = "RuntimeDefault"
                }
              }

              securityContext = {
                allowPrivilegeEscalation = false
                readOnlyRootFilesystem   = true
                capabilities = {
                  drop = ["ALL"]
                }
              }
            })
          }
        },
        {
          repoURL        = var.components_repo
          path           = var.components_path
          targetRevision = "loki"

          helm = {
            releaseName = "${local.app_name}-components"

            values = yamlencode({
              app = {
                deployedBy = lookup(local.labels, "app.kubernetes.io/deployed-by", "unknown")
                domain     = "${local.app_name}.${var.domain}"
                managedBy  = lookup(local.labels, "app.kubernetes.io/managed-by", "unknown")
                name       = local.app_name
                namespace  = kubernetes_namespace_v1.podinfo_ns.metadata[0].name
                org        = var.owner
                ou         = var.owner
                owner      = var.owner
                port       = 9898
              }

              clusterIssuer = "self-signed-ca-cluster-issuer"
              gatewayClass  = "door-istio"
            })
          }
        }
      ]

      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = kubernetes_namespace_v1.podinfo_ns.metadata[0].name
      }

      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }

        syncOptions = ["CreateNamespace=true"]
      }
    }
  }

  depends_on = [
    kubernetes_namespace_v1.podinfo_ns
  ]
}