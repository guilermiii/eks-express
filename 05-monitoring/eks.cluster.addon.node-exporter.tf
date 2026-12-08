# CSI EBS Driver
resource "aws_eks_addon" "node_exporter" {
  cluster_name = data.terraform_remote_state.eks.outputs.eks_cluster.name
  addon_name   = "prometheus-node-exporter"
}