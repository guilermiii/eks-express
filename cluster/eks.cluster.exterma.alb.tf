# criando a especificaco do AWS Load Balancer Controller via Helm
resource "helm_release" "load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  #version    = "3.6.3"
  namespace  = "kube-system"

# nota: os valores "vpcId", "region", "serviceAccount" são necessários, no registry
# são listados como opcionais, comigo não subiu sem esses parametros.
# Até sobe sem o serviceAccount, mas na hora que deploya um Ingress o alb não é criado
# throubleshoting pego nas aulas utilizando os logs e o describre no EKS
  set = [
    {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
    },
    {
      name  = "serviceAccount.create"
      value = true
    },
    {
      name  = "clusterName"
      value = aws_eks_cluster.this.id
    },
    {
      name = "vpcId"
      value = data.aws_vpc.this.id
    },
    {
      name = "region"
      value = var.region
    },
    {
    # passando a role arn para que ao criar o ingress o alb consiga ser criado
      name = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = aws_iam_role.load_balancer_controller.arn
    }
  ]
# estava tendo problemas de race condition, ao criar rodar terraform apply com nada provisionado.
# Esse bloco tava sendo executado antes de criar as policies.
  depends_on = [aws_iam_role_policy_attachment.load_balancer_controller, aws_eks_access_policy_association.admin_user]
}
