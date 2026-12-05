# definindo as permisões basicas necessárias a nivel do node group
resource "aws_iam_role" "eks_cluster_node_group" {
  name = "eks-express-node-group"

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

# permisoes para gerenciar instancias ec2
resource "aws_iam_role_policy_attachment" "eks_cluster_node_group_AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_cluster_node_group.name
}

# permisoes para gerencia toda a parte de rede
resource "aws_iam_role_policy_attachment" "eks_cluster_node_group_AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_cluster_node_group.name
}

# permissoes pull de imagens no ecr
resource "aws_iam_role_policy_attachment" "eks_cluster_node_group_AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_cluster_node_group.name
}

resource "aws_iam_role_policy_attachment" "eks_cluster_node_group_AmazonSSMManagedInstanceCore" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.eks_cluster_node_group.name
}

