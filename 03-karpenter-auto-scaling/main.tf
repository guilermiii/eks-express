terraform {
  required_version = "> 1.11.0"
  backend "s3" {
    bucket       = "eks-express-guilermiii" # Valores devem ser fixos, sem variavel
    key          = "prod/karpenter.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # Novo state locking nativo do S3
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubectl = {
      source  = "alekc/kubectl"
      version = "~> 2.1"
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

# Provider necessário para instalar pacotes dentro do kubernetes via Helm
provider "helm" {
  kubernetes = {
    host                   = data.terraform_remote_state.eks.outputs.eks_cluster.endpoint
    cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.eks_cluster.certificate_authority)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.eks_cluster.id]
      command     = "aws"
    }
  }
}

provider "kubernetes" {
  host                   = data.terraform_remote_state.eks.outputs.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.eks_cluster.certificate_authority)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.eks_cluster.id]
  }
}

# Provider necessário para criar o EC2NodeClass e o NodePool via kubectl_manifest
provider "kubectl" {
  host                   = data.terraform_remote_state.eks.outputs.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.eks_cluster.certificate_authority)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.eks_cluster.id]
  }
}