# karpenter-resources.tf

# 1. Define as configurações de infraestrutura AWS para os nós (AMI, Role, Subnets, Security Groups)
resource "kubectl_manifest" "karpenter_node_class" {
  yaml_body = yamlencode({
    apiVersion = "karpenter.k8s.aws/v1" # API estável v1
    kind       = "EC2NodeClass"
    metadata = {
      name = "default"
    }
    spec = {
      # Nome da IAM Role anexada às instâncias EC2 criadas pelo Karpenter
    role = aws_iam_role.karpenter_node.name 

      # Usa automaticamente a AMI oficial mais recente do Amazon Linux 2023 para EKS
      amiSelectorTerms = [
        {
          alias = "al2023@latest"
        }
      ]

      # Descobre dinamicamente as subnets marcadas com a tag do cluster
      subnetSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = data.terraform_remote_state.eks.outputs.eks_cluster.name
          }
        }
      ]

      # Descobre dinamicamente os security groups marcados com a tag do cluster
      securityGroupSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = data.terraform_remote_state.eks.outputs.eks_cluster.name
          }
        }
      ]
    }
  })

  # Só cria o EC2NodeClass depois que o chart de CRDs e o controller estiverem prontos
  depends_on = [
    helm_release.karpenter_crd,
    helm_release.karpenter
  ]
}

# 2. Define as regras de agendamento, tipos de máquina e consolidação de custos
resource "kubectl_manifest" "karpenter_node_pool" {
  yaml_body = yamlencode({
    apiVersion = "karpenter.sh/v1" # API estável v1
    kind       = "NodePool"
    metadata = {
      name = "default"
    }
    spec = {
      template = {
        spec = {
          # Conecta este NodePool ao EC2NodeClass criado acima
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = "default"
          }

          # Restrições de hardware e modelo de cobrança permitidos
          requirements = [
            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = ["amd64"]
            },
            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = ["spot", "on-demand"] # Prioriza Spot e faz fallback para On-Demand
            },
            {
              key      = "karpenter.k8s.aws/instance-category"
              operator = "In"
              values   = ["c", "m", "r", "t"]
            },
            {
              key      = "karpenter.k8s.aws/instance-generation"
              operator = "Gt"
              values   = ["2"] # Evita gerações muito antigas (ex: t2, m2)
            }
          ]
        }
      }

      # Consolidação automática: desliga ou substitui nós ociosos para reduzir custos
      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "1m"
      }
    }
  })

  # O NodePool referencia o EC2NodeClass "default", então deve ser criado depois dele
  depends_on = [
    kubectl_manifest.karpenter_node_class
  ]
}