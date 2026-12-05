locals {
  eks_oidc_url = replace(data.terraform_remote_state.eks.outputs.eks_cluster.oidc_url, "https://", "")
}