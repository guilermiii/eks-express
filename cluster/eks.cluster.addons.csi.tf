# CSI EBS Driver
resource "aws_eks_addon" "container_storage_interface" {
  cluster_name             = aws_eks_cluster.this.name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = aws_iam_role.container_storage_interface.arn

# Evitar a inicialização concorrente ao cluster
# Também evitando de destruir policies antes do addon ser destruido
  depends_on = [
    aws_iam_openid_connect_provider.kubernetes,
    aws_iam_role_policy_attachment.container_storage_interface,
    aws_eks_node_group.this
  ]
}
