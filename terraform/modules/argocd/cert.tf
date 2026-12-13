locals {
  issuer = "self-signed-ca-cluster-issuer"
}

resource "kubernetes_manifest" "argo_cert" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "Certificate"

    metadata = {
      name      = "${local.app_name}-cert"
      namespace = local.app_name # certs are bound to namespaces
      labels    = local.labels
    }

    spec = {
      commonName = local.argo_domain

      dnsNames = [
        local.argo_domain
      ]

      isCA = true

      issuerRef = {
        name = local.issuer
        kind = "ClusterIssuer"
      }

      privateKey = {
        algorithm = "ECDSA"
        encoding  = "PKCS1"
        size      = 256
      }

      secretName = "${local.app_name}-tls"

      subject = {
        organizations = [
          var.owner
        ]
        organizationalUnits = [
          var.ou
        ]
      }
    }
  }
  depends_on = [helm_release.argocd]
}