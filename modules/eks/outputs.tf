output "cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "Nome do cluster EKS"
}

output "cluster_id" {
  value       = aws_eks_cluster.this.id
  description = "ID do cluster EKS"
}

output "cluster_arn" {
  value       = aws_eks_cluster.this.arn
  description = "ARN do cluster EKS"
}

output "cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "Endpoint da API do cluster EKS"
}

output "cluster_certificate_authority_data" {
  value       = aws_eks_cluster.this.certificate_authority[0].data
  description = "Certificado CA (base64) do cluster EKS"
}

output "cluster_security_group_id" {
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  description = "Security Group padrão gerenciado pelo cluster EKS"
}

output "oidc_issuer_url" {
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
  description = "URL do OIDC Issuer do cluster EKS"
}

output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.kubernetes.arn
  description = "ARN do Identity Provider OIDC do cluster EKS"
}

output "node_group_name" {
  value       = aws_eks_node_group.this.node_group_name
  description = "Nome do Managed Node Group base"
}
