variable "region" {
  type        = string
  description = "Região AWS"
  default     = "us-east-1"
}

variable "tags" {
  type        = map(string)
  description = "Tags padrão aplicadas aos recursos AWS"
}

variable "assume_role" {
  description = "Role IAM assumida pelo Terraform"
  type = object({
    arn         = string
    external_id = string
  })
}

variable "foundation_state" {
  description = "Localização do remote state S3 da stack 01-foundation"
  type = object({
    bucket = string
    key    = string
    region = string
  })
  default = {
    bucket = "eks-express-guilermiii"
    key    = "prod/foundation.tfstate"
    region = "us-east-1"
  }
}

variable "enable_alb_controller" {
  type        = bool
  description = "Habilita o AWS Load Balancer Controller"
  default     = true
}

variable "alb_controller_chart_version" {
  type        = string
  description = "Versão do chart Helm do AWS Load Balancer Controller"
  default     = "3.6.3"
}

variable "enable_external_dns" {
  type        = bool
  description = "Habilita o External DNS com Cloudflare"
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
}

variable "enable_karpenter" {
  type        = bool
  description = "Habilita o auto scaling com Karpenter"
  default     = true
}

variable "karpenter_version" {
  type        = string
  description = "Versão dos charts OCI do Karpenter"
  default     = "1.3.0"
}

variable "karpenter_node_pool_config" {
  description = "Configurações do EC2NodeClass e NodePool do Karpenter"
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

variable "enable_monitoring" {
  type        = bool
  description = "Habilita a stack de observabilidade (Node Exporter + AMP + AMG)"
  default     = true
}

variable "prometheus_workspace_alias" {
  type        = string
  description = "Alias do workspace Amazon Managed Prometheus"
  default     = "eks-express-prometheus"
}

variable "prometheus_scrape_interval" {
  type        = string
  description = "Intervalo de coleta do AMP Managed Scraper"
  default     = "30s"
}

variable "grafana_authentication_providers" {
  type        = list(string)
  description = "Provedores de autenticação do Amazon Managed Grafana"
  default     = ["AWS_SSO"]
}
