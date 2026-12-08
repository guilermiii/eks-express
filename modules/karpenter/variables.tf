variable "region" {
  type        = string
  description = "Região AWS do cluster EKS"
}

variable "cluster_name" {
  type        = string
  description = "Nome do cluster EKS"
}

variable "cluster_security_group_id" {
  type        = string
  description = "ID do Security Group padrão do cluster EKS"
}

variable "node_group_name" {
  type        = string
  description = "Nome do Managed Node Group onde o controller do Karpenter será agendado"
}

variable "oidc_provider_arn" {
  type        = string
  description = "ARN do OIDC Provider do cluster EKS"
}

variable "oidc_issuer_url" {
  type        = string
  description = "URL do OIDC Issuer do cluster EKS"
}

variable "karpenter_version" {
  type        = string
  description = "Versão do chart OCI do Karpenter (CRDs e Controller)"
  default     = "1.3.0"
}

variable "node_pool_config" {
  description = "Parâmetros do EC2NodeClass e NodePool padrão do Karpenter"
  type = object({
    name                    = optional(string, "default")
    ami_alias               = optional(string, "al2023@latest")
    architectures           = optional(list(string), ["amd64"])
    capacity_types          = optional(list(string), ["spot", "on-demand"])
    instance_categories     = optional(list(string), ["c", "m", "r", "t"])
    min_instance_generation = optional(string, "2")
    consolidation_policy    = optional(string, "WhenEmptyOrUnderutilized")
    consolidate_after       = optional(string, "1m")
  })
  default = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos AWS do módulo"
  default     = {}
}
