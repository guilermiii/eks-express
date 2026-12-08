variable "region" {
  type        = string
  description = "Região AWS"
  default     = "us-east-1"
}

variable "tags" {
  type        = map(string)
  description = "Tags padrão aplicadas a todos os recursos"
}

variable "assume_role" {
  description = "Role IAM assumida pelo Terraform"
  type = object({
    arn         = string
    external_id = string
  })
}

variable "name_prefix" {
  type        = string
  description = "Prefixo de nomenclatura dos recursos de rede"
  default     = "eks-express-prod"
}

variable "vpc_cidr" {
  type        = string
  description = "Bloco CIDR da VPC"
  default     = "10.0.0.0/24"
}

variable "public_subnets" {
  description = "Subnets públicas indexadas por AZ"
  type = map(object({
    cidr_block              = string
    availability_zone       = string
    map_public_ip_on_launch = optional(bool, true)
  }))
}

variable "private_subnets" {
  description = "Subnets privadas do EKS indexadas por AZ"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
}

variable "observability_subnets" {
  description = "Subnets privadas de observabilidade indexadas por AZ"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
}

variable "cluster_name" {
  type        = string
  description = "Nome do cluster EKS"
  default     = "eks-express-cluster"
}

variable "cluster_version" {
  type        = string
  description = "Versão do Kubernetes no EKS"
  default     = "1.35"
}

variable "admin_principal_arn" {
  type        = string
  description = "ARN do usuário/role IAM com acesso de administrador ao cluster EKS"
}

variable "node_group" {
  description = "Configuração do Managed Node Group base"
  type = object({
    name            = string
    instance_types  = optional(list(string), ["t3.small"])
    capacity_type   = optional(string, "ON_DEMAND")
    ami_type        = optional(string, "AL2023_x86_64_STANDARD")
    desired_size    = optional(number, 3)
    max_size        = optional(number, 3)
    min_size        = optional(number, 3)
    max_unavailable = optional(number, 1)
  })
}

variable "enable_waf" {
  type        = bool
  description = "Habilita o provisionamento da AWS WAFv2 Web ACL"
  default     = true
}

variable "waf_name" {
  type        = string
  description = "Nome da AWS WAFv2 Web ACL"
  default     = "waf-eks-express-webacl"
}

variable "waf_allowed_country_codes" {
  type        = list(string)
  description = "Países permitidos na regra 00-CountryChecker do WAF"
  default     = ["BR"]
}
