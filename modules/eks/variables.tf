variable "cluster_name" {
  type        = string
  description = "Nome do cluster Amazon EKS"
}

variable "cluster_version" {
  type        = string
  description = "Versão do Kubernetes no Amazon EKS"
  default     = "1.35"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "IDs das subnets privadas usadas pelo Control Plane e pelo Managed Node Group"
}

variable "observability_subnet_ids" {
  type        = list(string)
  description = "IDs das subnets privadas de observabilidade associadas ao Control Plane EKS"
  default     = []
}

variable "admin_principal_arn" {
  type        = string
  description = "ARN do usuário ou role IAM com permissão de administrador do cluster"
}

variable "enabled_cluster_log_types" {
  type        = list(string)
  description = "Tipos de logs do Control Plane enviados ao CloudWatch"
  default = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler",
  ]
}

variable "authentication_mode" {
  type        = string
  description = "Modo de autenticação do cluster EKS"
  default     = "API_AND_CONFIG_MAP"
}

variable "bootstrap_cluster_creator_admin_permissions" {
  type        = bool
  description = "Concede permissão de administrador ao criador do cluster durante o bootstrap"
  default     = true
}

variable "node_group" {
  description = "Configurações do Managed Node Group base do cluster"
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

variable "enable_metrics_server" {
  type        = bool
  description = "Habilita o EKS Add-on oficial metrics-server"
  default     = true
}

variable "enable_ebs_csi_driver" {
  type        = bool
  description = "Habilita o EKS Add-on oficial aws-ebs-csi-driver com IRSA"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos do módulo"
  default     = {}
}
