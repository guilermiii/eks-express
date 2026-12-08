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
