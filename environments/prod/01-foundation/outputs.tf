output "network" {
  description = "Outputs da camada de rede"
  value = {
    vpc_id                   = module.network.vpc_id
    internet_gateway_id      = module.network.internet_gateway_id
    public_subnet_ids        = module.network.public_subnet_ids
    private_subnet_ids       = module.network.private_subnet_ids
    observability_subnet_ids = module.network.observability_subnet_ids
    public_route_table_id    = module.network.public_route_table_id
    private_route_table_ids  = module.network.private_route_table_ids
  }
}

output "eks" {
  description = "Outputs do cluster EKS"
  value = {
    cluster_name                       = module.eks.cluster_name
    cluster_id                         = module.eks.cluster_id
    cluster_arn                        = module.eks.cluster_arn
    cluster_endpoint                   = module.eks.cluster_endpoint
    cluster_certificate_authority_data = module.eks.cluster_certificate_authority_data
    cluster_security_group_id          = module.eks.cluster_security_group_id
    oidc_issuer_url                    = module.eks.oidc_issuer_url
    oidc_provider_arn                  = module.eks.oidc_provider_arn
    node_group_name                    = module.eks.node_group_name
  }
}

output "waf" {
  description = "Outputs da AWS WAFv2 Web ACL"
  value = var.enable_waf ? {
    web_acl_id       = module.waf[0].web_acl_id
    web_acl_arn      = module.waf[0].web_acl_arn
    web_acl_capacity = module.waf[0].web_acl_capacity
  } : null
}
