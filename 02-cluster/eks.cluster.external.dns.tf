# Especificacao do External DNS via Helm
resource "helm_release" "external_dns" {
  name             = "external-dns"
  repository       = "https://kubernetes-sigs.github.io/external-dns/"
  chart            = "external-dns"
  version          = "1.16.1"
  namespace        = kubernetes_namespace_v1.external_dns.metadata[0].name
  create_namespace = false
  cleanup_on_fail  = true
# Evitando race condition e amarrando o external-dns ao cluster que estou utilizando
# Em cenário de vários clusters náo ter isso seria um problema.
  depends_on = [
    kubernetes_secret_v1.this,
    aws_eks_node_group.this
  ]

  set = [
    {
      type  = "string"
      name  = "provider.name"
      value = "cloudflare"
    },
    {
      type  = "string"
      name  = "env[0].name"
      value = "CF_API_TOKEN"
    },
    {
      type  = "string"
      name  = "env[0].valueFrom.secretKeyRef.name"
      value = kubernetes_secret_v1.this.metadata[0].name
    },
    {
      type  = "string"
      name  = "env[0].valueFrom.secretKeyRef.key"
      value = "cloudflare_api_token"
    },
  ]
}
