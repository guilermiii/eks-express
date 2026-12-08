# definicão do cluster 
# Casca do cluster, tudo que não envolve necessariamente especificacao do cluster.
resource "aws_eks_cluster" "this" {
  name     = "eks-express-cluster"
  version  = "1.35" # Manter e atualizar antes do prazo final
  role_arn = aws_iam_role.eks_cluster.arn
  enabled_cluster_log_types = [ # habilitando logs
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler",
  ]
  # configuracoes de autenticacao do kubectl -> Via API E/OU ConfigMap
  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }


  vpc_config {
    subnet_ids = concat(
      data.aws_subnets.private.ids,
      data.aws_subnets.observability.ids
    ) 
  }

  # esse parametro garante que em uma operacao de delete, ele nao apague
  # a policy antes do cluster, estamos criando a dependencia.
  # isso tem que estar configurado desde o dia 1. o depends on pode ser usado tambem
  # para problemas com race condition
  # Ensure that IAM Role permissions are created before and deleted
  # after EKS Cluster handling. Otherwise, EKS will not be able to
  # properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_AmazonEKSClusterPolicy,
  ]
}