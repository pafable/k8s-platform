locals {
  app_name = "loki"

  labels = {
    app                             = local.app_name
    "app.kubernetes.io/name"        = local.app_name
    "app.kubernetes.io/managed-by"  = "argo"
    "app.kubernetes.io/deployed-by" = "terraform"
    "app.kubernetes.io/owner"       = var.owner
  }
}

resource "kubernetes_namespace_v1" "loki_ns" {
  metadata {
    name   = local.app_name
    labels = local.labels
  }
}

resource "kubernetes_manifest" "loki" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"

    metadata = {
      name      = local.app_name
      namespace = "argocd" # argo-cd namespace
      labels    = local.labels
    }

    spec = {
      project = var.project
      sources = [
        {
          repoURL        = var.helm_repo
          chart          = local.app_name
          targetRevision = var.chart_version

          helm = {
            releaseName = local.app_name
            values      = yamlencode(local.loki_values)
          }
        },
        {
          repoURL        = var.components_repo
          path           = var.components_path
          targetRevision = var.components_revision

          helm = {
            releaseName = "${local.app_name}-components"
            values      = yamlencode(local.components_values)
          }
        }
      ]

      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = kubernetes_namespace_v1.loki_ns.metadata[0].name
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
    kubernetes_namespace_v1.loki_ns
  ]
}