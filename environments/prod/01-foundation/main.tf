module "network" {
  source = "../../../modules/network"

  name_prefix           = var.name_prefix
  vpc_cidr              = var.vpc_cidr
  cluster_name          = var.cluster_name
  public_subnets        = var.public_subnets
  private_subnets       = var.private_subnets
  observability_subnets = var.observability_subnets
  tags                  = var.tags
}

module "eks" {
  source = "../../../modules/eks"

  cluster_name             = var.cluster_name
  cluster_version          = var.cluster_version
  private_subnet_ids       = module.network.private_subnet_ids
  observability_subnet_ids = module.network.observability_subnet_ids
  admin_principal_arn      = var.admin_principal_arn
  node_group               = var.node_group
  tags                     = var.tags
}

module "waf" {
  count  = var.enable_waf ? 1 : 0
  source = "../../../modules/security-waf"

  name                  = var.waf_name
  allowed_country_codes = var.waf_allowed_country_codes
  tags                  = var.tags
}
