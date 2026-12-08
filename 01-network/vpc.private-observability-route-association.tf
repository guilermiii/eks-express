resource "aws_route_table_association" "observability" {
  # count -> quantas vezes esse bloco vai repetir.
  count          = length(aws_subnet.private_observability)
  subnet_id      = aws_subnet.private_observability[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}