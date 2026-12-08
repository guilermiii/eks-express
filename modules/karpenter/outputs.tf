output "controller_role_arn" {
  value       = aws_iam_role.karpenter_controller.arn
  description = "ARN da IAM Role (IRSA) do controller do Karpenter"
}

output "node_role_arn" {
  value       = aws_iam_role.karpenter_node.arn
  description = "ARN da IAM Role dos nós EC2 provisionados pelo Karpenter"
}

output "node_role_name" {
  value       = aws_iam_role.karpenter_node.name
  description = "Nome da IAM Role dos nós EC2 provisionados pelo Karpenter"
}
