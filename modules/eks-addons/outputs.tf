output "alb_controller_role_arn" {
  value       = try(aws_iam_role.load_balancer_controller[0].arn, null)
  description = "ARN da IAM Role (IRSA) do AWS Load Balancer Controller"
}

output "external_dns_role_arn" {
  value       = try(aws_iam_role.external_dns[0].arn, null)
  description = "ARN da IAM Role (IRSA) do External DNS"
}
