data "terraform_remote_state" "eks" {
  backend = "s3"
  config = {
    bucket = "eks-express-guilermiii" # Valores devem ser fixos, sem variavel
    key    = "prod/cluster.tfstate"
    region = "us-east-1"
  }
}

