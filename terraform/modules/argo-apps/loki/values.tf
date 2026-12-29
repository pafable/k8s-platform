locals {
  loki_values = yamlencode({
    deploymentMode = "Monolithic"

    loki = {
      auth_enabled = false

      commonConfig = {
        replication_factor = var.replicas
      }

      schemaConfig = {
        configs = [
          {
            from         = "2024-04-01"
            store        = "tsdb"
            object_store = "filesystem"
            schema       = "v13"
            index = {
              prefix = "loki_index_"
              period = "24h"
            }
          }
        ]
      }

      storage = {
        type = "filesystem"
      }
    }

    backend = {
      replicas = 0
    }

    chunksCache = {
      enabled = false
    }

    gateway = {
      enabled = false
    }

    read = {
      replicas = 0
    }

    resultsCache = {
      enabled = false
    }

    singleBinary = {
      replicas = 1

      persistence = {
        enabled = true
        size    = "15Gi"
      }
    }

    write = {
      replicas = 0
    }
  })

  components_values = yamlencode({
    app = {
      deployedBy = lookup(local.labels, "app.kubernetes.io/deployed-by", "unknown")
      domain     = "${local.app_name}.${var.domain}"
      managedBy  = lookup(local.labels, "app.kubernetes.io/managed-by", "unknown")
      name       = local.app_name
      namespace  = kubernetes_namespace_v1.loki_ns.metadata[0].name
      org        = var.owner
      ou         = var.owner
      owner      = var.owner
      port       = var.http_port
    }

    clusterIssuer = var.cluster_issuer
    gatewayClass  = var.gateway_class
  })
}