resource "aws_eks_addon" "metrics_server" {
  count = var.enable_metrics_server ? 1 : 0

  cluster_name = aws_eks_cluster.this.name
  addon_name   = "metrics-server"

  tags = var.tags

  depends_on = [aws_eks_node_group.this]
}

resource "aws_eks_addon" "ebs_csi_driver" {
  count = var.enable_ebs_csi_driver ? 1 : 0

  cluster_name             = aws_eks_cluster.this.name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = aws_iam_role.ebs_csi_driver[0].arn

  tags = var.tags

  depends_on = [
    aws_iam_openid_connect_provider.kubernetes,
    aws_iam_role_policy_attachment.ebs_csi_driver,
    aws_eks_node_group.this
  ]
}
