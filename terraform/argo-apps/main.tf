module "podinfo" {
  source   = "../modules/argo-apps/podinfo"
  replicas = 3
}
