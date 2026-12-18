locals {
  app_name = "podinfo"

  labels = {
    app                             = local.app_name
    "app.kubernetes.io/name"        = local.app_name
    "app.kubernetes.io/managed-by"  = "terraform"
    "app.kubernetes.io/deployed-by" = "argo"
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
      namespace = kubernetes_namespace_v1.podinfo_ns.metadata[0].name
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
            relaseName = local.app_name
            valuesObject = {
              replicaCount = var.replicas
            }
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
}