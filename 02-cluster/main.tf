terraform {
  required_version = "> 1.11.0"
  backend "s3" {
    bucket       = "eks-express-guilermiii" # Valores devem ser fixos, sem variavel
    key          = "prod/cluster.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # Novo state locking nativo do S3
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = var.tags
  }
  assume_role {
    role_arn    = var.assume_role.arn
    external_id = var.assume_role.external_id
  }
}
# provider necessário para instalar pacotes dentro do kubernetes
# como exemplo o proprio aws Load balancer - instalado via helm
provider "helm" {
  kubernetes = {
    host                   = aws_eks_cluster.this.endpoint
    cluster_ca_certificate = base64decode(aws_eks_cluster.this.certificate_authority[0].data)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      args        = ["eks", "get-token", "--cluster-name", aws_eks_cluster.this.id]
      command     = "aws"
    }
  }
}
provider "kubernetes" {
  host                   = aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.this.certificate_authority[0].data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", aws_eks_cluster.this.name]
  }
}