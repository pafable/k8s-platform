locals {
  app_name   = "metallb"
  repo       = "https://metallb.github.io/metallb"
  chart_name = local.app_name

  labels = {
    "app.kubernetes.io/name"       = local.app_name
    "app.kubernetes.io/managed-by" = "terraform"
    "app.kubernetes.io/owner"      = var.owner
    # these 3 below are needed to deploy metallb
    "pod-security.kubernetes.io/enforce" = "privileged"
    "pod-security.kubernetes.io/audit"   = "privileged"
    "pod-security.kubernetes.io/warn"    = "privileged"
  }
}

resource "kubernetes_namespace_v1" "metal_lb_ns" {
  metadata {
    name   = "${local.app_name}-system"
    labels = local.labels
  }
}

resource "helm_release" "metal_lb" {
  atomic           = true
  chart            = local.chart_name
  cleanup_on_fail  = true
  create_namespace = false
  force_update     = true
  name             = local.app_name
  namespace        = kubernetes_namespace_v1.metal_lb_ns.metadata[0].name
  repository       = local.repo
  version          = var.metallb_version
}