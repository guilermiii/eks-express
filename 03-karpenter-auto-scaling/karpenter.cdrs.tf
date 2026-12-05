# instalando os 3 CRDs necessários via Helm
resource "helm_release" "karpenter_crd" {
  name             = "karpenter-crd"
  namespace        = "kube-system"
  create_namespace = false # kube-system já existe por padrão no EKS
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter-crd"
  version          = var.karpenter_version

  # Garante que o Terraform aguarde a API do Kubernetes registrar os CRDs
  wait = true 
  
}