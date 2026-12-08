output "eks_addons" {
  description = "Outputs dos controllers in-cluster"
  value = {
    alb_controller_role_arn = module.eks_addons.alb_controller_role_arn
    external_dns_role_arn   = module.eks_addons.external_dns_role_arn
  }
}

output "karpenter" {
  description = "Outputs do Karpenter"
  value = var.enable_karpenter ? {
    controller_role_arn = module.karpenter[0].controller_role_arn
    node_role_arn       = module.karpenter[0].node_role_arn
    node_role_name      = module.karpenter[0].node_role_name
  } : null
}

output "monitoring" {
  description = "Outputs da stack de observabilidade"
  value = var.enable_monitoring ? {
    prometheus_workspace_id    = module.monitoring[0].prometheus_workspace_id
    prometheus_workspace_arn   = module.monitoring[0].prometheus_workspace_arn
    prometheus_scraper_id      = module.monitoring[0].prometheus_scraper_id
    grafana_workspace_id       = module.monitoring[0].grafana_workspace_id
    grafana_workspace_endpoint = module.monitoring[0].grafana_workspace_endpoint
  } : null
}
