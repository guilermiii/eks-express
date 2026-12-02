# Arquivo de variaveis
variable "region" {
  type        = string
  description = "regiao da aws"
}

variable "tags" {
  type = map(string)
}

variable "assume_role" {
  type = object({
    arn         = string
    external_id = string
  })
}

variable "remote_backend" {
  type        = string
  description = "back-end remoto"
}

variable "cloudflare" {
  type = object({
    api_token = string
    email     = string
    domain    = string
  })
}

variable "admin_principal_arn" {
  type        = string
  description = "ARN do usuario/role IAM com acesso de administrador ao cluster"
  default     = "arn:aws:iam::034797416371:user/admin"
}

