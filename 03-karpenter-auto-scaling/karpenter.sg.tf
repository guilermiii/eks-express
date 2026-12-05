resource "aws_ec2_tag" "cluster_security_group" {
  resource_id = data.terraform_remote_state.eks.outputs.eks_cluster.security_group
  key = "karpenter.sh/discovery"
  value = data.terraform_remote_state.eks.outputs.eks_cluster.name

}