# configurando o acesso de admin ao cluster utilizando um arn de um usuario cadastrado no IAM
# como o meu usuario de console é o mesmo da CLI, não preciso criar mais de um
# Adapte ao seu uso via variavel admin_principal_arn

resource "aws_eks_access_entry" "admin_user" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.admin_principal_arn
  type          = "STANDARD"
}

# Criando a association da policy ao usuario
resource "aws_eks_access_policy_association" "admin_user" {
  cluster_name  = aws_eks_cluster.this.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = var.admin_principal_arn
  # resolve o race condition
  depends_on = [aws_eks_access_entry.admin_user]
  # Aqui é possivel passar a nivel de namespace dentro de um cluster.     
  access_scope {
    type = "cluster"
  }
}
