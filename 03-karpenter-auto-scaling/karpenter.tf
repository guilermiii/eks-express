# karpenter.tf
resource "helm_release" "karpenter" {
  name             = "karpenter"
  namespace        = "kube-system"
  create_namespace = false
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter"
  version          = var.karpenter_version

  # yamlencode converte objetos HCL em YAML válido sem precisar de arquivos externos
values = [
    yamlencode({
      settings = {
        clusterName       = data.terraform_remote_state.eks.outputs.eks_cluster.name
      }
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.karpenter_controller.arn
        }
      }
      affinity = {
        nodeAffinity = {
          requiredDuringSchedulingIgnoredDuringExecution = {
            nodeSelectorTerms = [
              {
                matchExpressions = [
                  {
                    key      = "karpenter.sh/nodepool"
                    operator = "DoesNotExist"
                  },
                  {
                    key      = "eks.amazonaws.com/nodegroup"
                    operator = "In"
                    values   = [data.terraform_remote_state.eks.outputs.eks_cluster.nodegroup_name]
                  }
                ]
              }
            ]
          }
        }
        podAntiAffinity = {
          requiredDuringSchedulingIgnoredDuringExecution = [
            {
              topologyKey = "kubernetes.io/hostname"
            }
          ]
        }
      }
    })
  ]

  # nunca subir o controller antes dos CRDs existirem
  depends_on = [
    helm_release.karpenter_crd
  ]
}