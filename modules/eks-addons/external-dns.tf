resource "kubernetes_namespace_v1" "external_dns" {
  count = var.enable_external_dns ? 1 : 0

  metadata {
    name = "external-dns"
  }
}

resource "kubernetes_secret_v1" "cloudflare_api_token" {
  count = var.enable_external_dns ? 1 : 0

  metadata {
    name      = "cloudflare-api-token"
    namespace = kubernetes_namespace_v1.external_dns[0].metadata[0].name
  }

  data = {
    cloudflare_api_token = var.cloudflare.api_token
  }

  depends_on = [kubernetes_namespace_v1.external_dns]
}

resource "helm_release" "external_dns" {
  count = var.enable_external_dns ? 1 : 0

  name             = "external-dns"
  repository       = "https://kubernetes-sigs.github.io/external-dns/"
  chart            = "external-dns"
  version          = var.external_dns_chart_version
  namespace        = kubernetes_namespace_v1.external_dns[0].metadata[0].name
  create_namespace = false
  cleanup_on_fail  = true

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
      value = kubernetes_secret_v1.cloudflare_api_token[0].metadata[0].name
    },
    {
      type  = "string"
      name  = "env[0].valueFrom.secretKeyRef.key"
      value = "cloudflare_api_token"
    },
  ]

  depends_on = [kubernetes_secret_v1.cloudflare_api_token]
}
