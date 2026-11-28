# https://docs.aws.amazon.com/eks/latest/userguide/ebs-csi.html
# console - IAM > Identity Provider > Add provider - OpenID Connect
resource "aws_iam_openid_connect_provider" "kubernetes" {
  # Provider URL (Cluster EKS OIDC) Disponivel no console
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
  client_id_list = [
    "sts.amazonaws.com",
  ]
}
# habilitando CSI
resource "aws_iam_role" "container_storage_interface" {
  name = "AmazonEKS_EFS_CSI_DriverRole"
  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.kubernetes.arn
      }
      Condition = {
        StringEquals = {
          "${local.eks_oidc_url}:aud" = "sts.amazonaws.com"
          "${local.eks_oidc_url}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
        }
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "container_storage_interface" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
  role       = aws_iam_role.container_storage_interface.name
}