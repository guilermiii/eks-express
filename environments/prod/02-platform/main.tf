module "eks_addons" {
  source = "../../../modules/eks-addons"

  region                       = var.region
  vpc_id                       = local.network.vpc_id
  cluster_name                 = local.eks.cluster_name
  oidc_provider_arn            = local.eks.oidc_provider_arn
  oidc_issuer_url              = local.eks.oidc_issuer_url
  enable_alb_controller        = var.enable_alb_controller
  alb_controller_chart_version = var.alb_controller_chart_version
  enable_external_dns          = var.enable_external_dns
  external_dns_chart_version   = var.external_dns_chart_version
  cloudflare                   = var.cloudflare
  tags                         = var.tags
}

module "karpenter" {
  count  = var.enable_karpenter ? 1 : 0
  source = "../../../modules/karpenter"

  region                    = var.region
  cluster_name              = local.eks.cluster_name
  cluster_security_group_id = local.eks.cluster_security_group_id
  node_group_name           = local.eks.node_group_name
  oidc_provider_arn         = local.eks.oidc_provider_arn
  oidc_issuer_url           = local.eks.oidc_issuer_url
  karpenter_version         = var.karpenter_version
  node_pool_config          = var.karpenter_node_pool_config
  tags                      = var.tags
}

module "monitoring" {
  count  = var.enable_monitoring ? 1 : 0
  source = "../../../modules/monitoring"

  cluster_name                     = local.eks.cluster_name
  cluster_arn                      = local.eks.cluster_arn
  cluster_security_group_id        = local.eks.cluster_security_group_id
  observability_subnet_ids         = local.network.observability_subnet_ids
  prometheus_workspace_alias       = var.prometheus_workspace_alias
  scrape_interval                  = var.prometheus_scrape_interval
  grafana_authentication_providers = var.grafana_authentication_providers
  tags                             = var.tags
}
