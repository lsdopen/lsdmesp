resource "helm_release" "polaris" {
  count         = var.enabled ? 1 : 0
  name          = "polaris"
  chart         = "${path.module}/charts/polaris"
  namespace     = "lsdmesp"
  wait          = true
  wait_for_jobs = true
}
