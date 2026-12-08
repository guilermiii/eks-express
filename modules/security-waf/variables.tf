variable "name" {
  type        = string
  description = "Nome da AWS WAFv2 Web ACL"
}

variable "scope" {
  type        = string
  description = "Escopo da Web ACL (REGIONAL ou CLOUDFRONT)"
  default     = "REGIONAL"
}

variable "allowed_country_codes" {
  type        = list(string)
  description = "Lista de códigos ISO de países permitidos sem marcação de suspeita"
  default     = ["BR"]
}

variable "suspicious_label_name" {
  type        = string
  description = "Nome do label aplicado a requisições suspeitas"
  default     = "nsse:suspicious:request"
}

variable "managed_rule_groups" {
  description = "Grupos de regras gerenciadas AWS avaliados em modo count na pipeline"
  type = list(object({
    name                    = string
    priority                = number
    managed_rule_group_name = string
    vendor_name             = optional(string, "AWS")
  }))
  default = [
    {
      name                    = "01-AWSManagedRulesAmazonIpReputationList"
      priority                = 2
      managed_rule_group_name = "AWSManagedRulesAmazonIpReputationList"
    },
    {
      name                    = "02-AWSManagedRulesAnonymousIpList"
      priority                = 3
      managed_rule_group_name = "AWSManagedRulesAnonymousIpList"
    },
    {
      name                    = "03-AWSManagedRulesSQLiRuleSet"
      priority                = 4
      managed_rule_group_name = "AWSManagedRulesSQLiRuleSet"
    },
    {
      name                    = "04-AWSManagedRulesBotControlRuleSet"
      priority                = 5
      managed_rule_group_name = "AWSManagedRulesBotControlRuleSet"
    },
    {
      name                    = "05-AWSManagedRulesCommonRuleSet"
      priority                = 6
      managed_rule_group_name = "AWSManagedRulesCommonRuleSet"
    },
  ]
}

variable "custom_response_body" {
  description = "Configuração do corpo de resposta customizado para bloqueios 403"
  type = object({
    key          = string
    content      = string
    content_type = string
  })
  default = {
    key          = "403-CustomForbiddenResponse"
    content      = "You are not allowed to perform the action you requested."
    content_type = "APPLICATION_JSON"
  }
}

variable "visibility_config" {
  description = "Configuração de métricas e amostragem CloudWatch da Web ACL"
  type = object({
    cloudwatch_metrics_enabled = bool
    metric_name                = string
    sampled_requests_enabled   = bool
  })
  default = {
    cloudwatch_metrics_enabled = true
    metric_name                = "waf-eks-express-webacl-metrics"
    sampled_requests_enabled   = true
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos do módulo"
  default     = {}
}
