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

variable "karpenter_version" {
  type = string

}