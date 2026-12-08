output "web_acl_id" {
  value       = aws_wafv2_web_acl.this.id
  description = "ID da AWS WAFv2 Web ACL"
}

output "web_acl_arn" {
  value       = aws_wafv2_web_acl.this.arn
  description = "ARN da AWS WAFv2 Web ACL (para associação no Ingress/ALB)"
}

output "web_acl_capacity" {
  value       = aws_wafv2_web_acl.this.capacity
  description = "Capacidade (WCU) consumida pela Web ACL"
}
