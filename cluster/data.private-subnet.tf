# utilizando do bloco data para recuperar valores de VPC
data "aws_subnets" "private" {
  filter {
    name   = "map-public-ip-on-launch"
    values = [false]
  }
  filter {
    name   = "tag:Project"
    values = ["eks-not-so-simple-ecommerce"]
  }
}