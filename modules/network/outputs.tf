output "vpc_id" {
  value       = aws_vpc.this.id
  description = "ID da VPC criada"
}

output "internet_gateway_id" {
  value       = aws_internet_gateway.this.id
  description = "ID do Internet Gateway"
}

output "public_subnet_ids" {
  value       = [for s in aws_subnet.public : s.id]
  description = "Lista de IDs das subnets públicas"
}

output "private_subnet_ids" {
  value       = [for s in aws_subnet.private : s.id]
  description = "Lista de IDs das subnets privadas do EKS"
}

output "observability_subnet_ids" {
  value       = [for s in aws_subnet.observability : s.id]
  description = "Lista de IDs das subnets privadas de observabilidade"
}

output "public_route_table_id" {
  value       = aws_route_table.public.id
  description = "ID da tabela de rotas pública"
}

output "private_route_table_ids" {
  value       = [for rt in aws_route_table.private : rt.id]
  description = "Lista de IDs das tabelas de rotas privadas"
}
