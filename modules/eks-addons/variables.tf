variable "region" {
  type        = string
  description = "Região AWS onde o cluster EKS está hospedado"
}

variable "vpc_id" {
  type        = string
  description = "ID da VPC do cluster EKS"
}

variable "cluster_name" {
  type        = string
  description = "Nome do cluster EKS"
}

variable "oidc_provider_arn" {
  type        = string
  description = "ARN do OIDC Provider do cluster EKS"
}

variable "oidc_issuer_url" {
  type        = string
  description = "URL do OIDC Issuer do cluster EKS"
}

variable "enable_alb_controller" {
  type        = bool
  description = "Habilita a instalação do AWS Load Balancer Controller via Helm"
  default     = true
}

variable "alb_controller_chart_version" {
  type        = string
  description = "Versão do chart Helm do AWS Load Balancer Controller"
  default     = "3.6.3"
}

variable "enable_external_dns" {
  type        = bool
  description = "Habilita a instalação do External DNS (Cloudflare) via Helm"
  default     = true
}

variable "external_dns_chart_version" {
  type        = string
  description = "Versão do chart Helm do External DNS"
  default     = "1.16.1"
}

variable "cloudflare" {
  description = "Credenciais Cloudflare para o External DNS"
  type = object({
    api_token = string
    email     = string
    domain    = string
  })
  sensitive = true
  default = {
    api_token = ""
    email     = ""
    domain    = ""
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos AWS do módulo"
  default     = {}
}
