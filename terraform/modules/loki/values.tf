locals {
  values = [
    yamlencode({
      deploymentMode = "Monolithic"

      loki = {
        auth_enabled = false
        commonConfig = {
          replication_factor = 1
        }

        storage = {
          type = "filesystem"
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
      }

      singleBinary = {
        enabled  = true
        replicas = 1

        persistence = {
          size = "10Gi"
        }
      }

      gateway = {
        enabled = false
      }

      backend = {
        replicas = 0
      }

      read = {
        replicas = 0
      }

      write = {
        replicas = 0
      }

      chunksCache = {
        enabled = false
      }

      resultsCache = {
        enabled = false
      }
    })
  ]
}