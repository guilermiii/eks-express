# utilizando do bloco data para recuperar valores da VPC
data "aws_vpc" "this" {
  filter {
    name   = "tag:Project"
    values = ["eks-not-so-simple-ecommerce"]
  }
}