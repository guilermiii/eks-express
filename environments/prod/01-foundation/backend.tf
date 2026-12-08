terraform {
  required_version = "> 1.11.0"

  backend "s3" {
    bucket       = "eks-express-guilermiii"
    key          = "prod/foundation.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
