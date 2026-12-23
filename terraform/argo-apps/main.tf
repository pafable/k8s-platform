module "podinfo" {
  source   = "../modules/argo-apps/podinfo"
  replicas = 1
}

module "loki" {
  source  = "../modules/argo-apps/loki"
  project = "default"
}