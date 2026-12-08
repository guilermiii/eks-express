output "prometheus_workspace_id" {
  value       = aws_prometheus_workspace.this.id
  description = "ID do workspace Amazon Managed Prometheus"
}

output "prometheus_workspace_arn" {
  value       = aws_prometheus_workspace.this.arn
  description = "ARN do workspace Amazon Managed Prometheus"
}

output "prometheus_scraper_id" {
  value       = aws_prometheus_scraper.this.id
  description = "ID do AMP Managed Scraper associado ao cluster EKS"
}

output "grafana_workspace_id" {
  value       = aws_grafana_workspace.this.id
  description = "ID do workspace Amazon Managed Grafana"
}

output "grafana_workspace_endpoint" {
  value       = aws_grafana_workspace.this.endpoint
  description = "Endpoint HTTPS do workspace Amazon Managed Grafana"
}
