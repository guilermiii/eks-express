variable "cluster_name" {
  type        = string
  description = "Nome do cluster EKS monitorado"
}

variable "cluster_arn" {
  type        = string
  description = "ARN do cluster EKS monitorado pelo AMP Managed Scraper"
}

variable "cluster_security_group_id" {
  type        = string
  description = "ID do Security Group do cluster EKS usado pela VPC config do Grafana"
}

variable "observability_subnet_ids" {
  type        = list(string)
  description = "IDs das subnets privadas dedicadas à observabilidade (Scraper + Grafana)"
}

variable "prometheus_workspace_alias" {
  type        = string
  description = "Alias do workspace Amazon Managed Prometheus"
}

variable "prometheus_log_group_name" {
  type        = string
  description = "Nome do CloudWatch Log Group para logs do Amazon Managed Prometheus"
  default     = "/aws/prometheus/workspaces"
}

variable "prometheus_log_retention_days" {
  type        = number
  description = "Dias de retenção dos logs do Prometheus no CloudWatch"
  default     = 30
}

variable "scrape_interval" {
  type        = string
  description = "Intervalo de scrape do AMP Managed Scraper (ex: 30s)"
  default     = "30s"
}

variable "grafana_authentication_providers" {
  type        = list(string)
  description = "Provedores de autenticação do Amazon Managed Grafana (AWS_SSO ou SAML)"
  default     = ["AWS_SSO"]
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos do módulo"
  default     = {}
}
