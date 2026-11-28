# utilizando do bloco data para recuperar valores de VPC
data "aws_vpc" "this" {
  filter {
    name   = "tag:Project"
    values = ["eks-not-so-simple-ecommerce"]
  }
}