# utilizando do bloco data para recuperar valores de sub-nets privadas
data "aws_subnets" "observability" {
  filter {
    name   = "tag:Project"
    values = ["eks-express"]
  }
  filter {
    name   = "tag:Purpose"
    values = ["Observability"]
  }
}