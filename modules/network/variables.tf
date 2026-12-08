variable "name_prefix" {
  type        = string
  description = "Prefixo de nomenclatura para os recursos de rede (ex: eks-express-prod)"
}

variable "vpc_cidr" {
  type        = string
  description = "Bloco CIDR principal da VPC"
}

variable "cluster_name" {
  type        = string
  description = "Nome do cluster EKS usado na tag karpenter.sh/discovery das subnets privadas"
}

variable "public_subnets" {
  description = "Mapa de subnets públicas indexado por chave de AZ (ex: us-east-1a, us-east-1b)"
  type = map(object({
    cidr_block              = string
    availability_zone       = string
    map_public_ip_on_launch = optional(bool, true)
  }))
}

variable "private_subnets" {
  description = "Mapa de subnets privadas do EKS indexado pela mesma chave de AZ das public_subnets"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
}

variable "observability_subnets" {
  description = "Mapa de subnets privadas dedicadas à observabilidade (AMP/AMG) indexado pela mesma chave de AZ"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {}
}

variable "eks_subnet_purpose_tag" {
  type        = string
  description = "Valor da tag Purpose aplicada às subnets privadas do EKS"
  default     = "eks-express"
}

variable "observability_subnet_purpose_tag" {
  type        = string
  description = "Valor da tag Purpose aplicada às subnets privadas de observabilidade"
  default     = "Observability"
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais aplicadas aos recursos do módulo"
  default     = {}
}
