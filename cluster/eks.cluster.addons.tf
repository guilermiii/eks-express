# instalando recursos no cluster via addons oficiais AWS 
#Metrics Server
resource "aws_eks_addon" "metrics_server" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "metrics-server"
}

# EBS
resource "aws_eks_addon" "container_storage_interface" {
  cluster_name             = aws_eks_cluster.this.name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = aws_iam_role.container_storage_interface.arn
  depends_on               = [aws_iam_openid_connect_provider.kubernetes]
}

