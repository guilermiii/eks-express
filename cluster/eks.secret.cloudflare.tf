# Namespace para o External DNS
resource "kubernetes_namespace_v1" "external_dns" {
  metadata {
    name = "external-dns"
  }

  # Garante autenticação e capacidade computacional prontas antes de interagir com o cluster K8s
  # Isso garante também que no terraform destroy as policies não sejam excluidas
  # antes de destruir a namespace
  depends_on = [
    aws_eks_access_policy_association.admin_user,
    aws_eks_node_group.this
  ]
}

# Token de API do Cloudflare
# Aqui também temos dependencia, devido a race condition.
resource "kubernetes_secret_v1" "this" {
  depends_on = [kubernetes_namespace_v1.external_dns]

  metadata {
    name      = "cloudflare-api-token"
    namespace = kubernetes_namespace_v1.external_dns.metadata[0].name
  }

  data = {
    cloudflare_api_token = var.cloudflare.api_token
  }
}
