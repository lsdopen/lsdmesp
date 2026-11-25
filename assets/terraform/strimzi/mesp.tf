provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  debug = true
  kubernetes = {
    config_path = "~/.kube/config"
  }
}

module "ingress-nginx" {
  source  = "../ingress-nginx"
  enabled = var.enable-ingress-nginx

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }
}

module "cert-manager" {
  source  = "../cert-manager"
  enabled = var.enable-cert-manager

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.ingress-nginx]
}

module "observe" {
  source  = "../observe"
  enabled = var.enable-monitoring

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.ingress-nginx]
}

module "argo-cd" {
  source  = "../argo-cd"
  enabled = var.enable-argo-cd

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.ingress-nginx]
}

module "sealed-secrets" {
  source  = "../sealed-secrets"
  enabled = var.enable-sealed-secrets

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.ingress-nginx]
}

module "seaweedfs" {
  source  = "../seaweedfs"
  enabled = var.enable-seaweedfs

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.eks-blueprint-mesp]
}

module "nessi" {
  source  = "../nessi"
  enabled = var.enable-nessi

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.seaweedfs]
}

module "polaris" {
  source  = "../polaris"
  enabled = var.enable-polaris

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }

  depends_on = [module.seaweedfs]
}

data "kubernetes_nodes" "all_kube_nodes" {
  depends_on = [module.ingress-nginx]
}

resource "kubernetes_labels" "kafka_worker_labels" {
  count = var.number_kafka_brokers

  api_version = "v1"
  kind        = "Node"
  metadata {
    name = data.kubernetes_nodes.all_kube_nodes.nodes[count.index+1].metadata.0.name
  }
  labels = {
    "accept-pod" = "lsdmesp-broker-${count.index}"
  }
}

module "eks-blueprint-mesp" {
  source  = "app.terraform.io/lsdopen/eks-blueprint-mesp/aws"
  version = "1.6.3"

  # cluster_name             = "kind"
  base_url                 = "mesp.lsdopen.io"
  cluster_issuer_name      = "issuer"
  ingress_class_name       = "nginx"
  kafka_ingress_class_name = "nginx"
  kafka_ingress_enabled    = false

  namespace = "lsdmesp"

  strimzi = true
  strimzi_connect = true

  monitoring = var.enable-monitoring

  army_knife = {
    enabled  = var.enable-army-knife
    replicas = 1
  }

  strimzi_storage_class = "standard"

  depends_on = [
    module.ingress-nginx,
    module.cert-manager,
    module.observe,
    kubernetes_labels.kafka_worker_labels
  ]
}
