resource "aws_eks_addon" "node_exporter" {
  cluster_name = var.cluster_name
  addon_name   = "prometheus-node-exporter"

  tags = var.tags
}
