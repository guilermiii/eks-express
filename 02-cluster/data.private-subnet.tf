# utilizando do bloco data para recuperar valores de sub-nets privadas
data "aws_subnets" "private" {
  filter {
    name   = "map-public-ip-on-launch"
    values = [false]
  }
  filter {
    name   = "tag:Project"
    values = ["eks-express"]
  }
  filter {
    name   = "tag:Purpose"
    values = ["eks-express"]
  }
}