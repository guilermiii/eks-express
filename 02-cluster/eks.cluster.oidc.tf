# https://docs.aws.amazon.com/eks/latest/userguide/ebs-csi.html
# console - IAM > Identity Provider > Add provider - OpenID Connect
resource "aws_iam_openid_connect_provider" "kubernetes" {
  # Provider URL (Cluster EKS OIDC) Disponivel no console
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
  client_id_list = [
    "sts.amazonaws.com",
  ]
}
