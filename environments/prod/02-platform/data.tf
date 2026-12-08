data "terraform_remote_state" "foundation" {
  backend = "s3"

  config = {
    bucket = var.foundation_state.bucket
    key    = var.foundation_state.key
    region = var.foundation_state.region
  }
}

locals {
  network = data.terraform_remote_state.foundation.outputs.network
  eks     = data.terraform_remote_state.foundation.outputs.eks
}
