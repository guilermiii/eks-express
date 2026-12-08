resource "kubectl_manifest" "karpenter_node_class" {
  yaml_body = yamlencode({
    apiVersion = "karpenter.k8s.aws/v1"
    kind       = "EC2NodeClass"
    metadata = {
      name = var.node_pool_config.name
    }
    spec = {
      role = aws_iam_role.karpenter_node.name
      amiSelectorTerms = [
        {
          alias = var.node_pool_config.ami_alias
        }
      ]
      subnetSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = var.cluster_name
          }
        }
      ]
      securityGroupSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = var.cluster_name
          }
        }
      ]
    }
  })

  depends_on = [
    helm_release.karpenter_crd,
    helm_release.karpenter,
    aws_ec2_tag.cluster_security_group
  ]
}

resource "kubectl_manifest" "karpenter_node_pool" {
  yaml_body = yamlencode({
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"
    metadata = {
      name = var.node_pool_config.name
    }
    spec = {
      template = {
        spec = {
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = var.node_pool_config.name
          }
          requirements = [
            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = var.node_pool_config.architectures
            },
            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = var.node_pool_config.capacity_types
            },
            {
              key      = "karpenter.k8s.aws/instance-category"
              operator = "In"
              values   = var.node_pool_config.instance_categories
            },
            {
              key      = "karpenter.k8s.aws/instance-generation"
              operator = "Gt"
              values   = [var.node_pool_config.min_instance_generation]
            }
          ]
        }
      }
      disruption = {
        consolidationPolicy = var.node_pool_config.consolidation_policy
        consolidateAfter    = var.node_pool_config.consolidate_after
      }
    }
  })

  depends_on = [
    kubectl_manifest.karpenter_node_class
  ]
}
