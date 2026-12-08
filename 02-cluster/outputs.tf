output "eks_cluster" {
    value = {
        certificate_authority = aws_eks_cluster.this.certificate_authority[0].data
        name = aws_eks_cluster.this.name
        arn = aws_eks_cluster.this.arn
        id = aws_eks_cluster.this.id
        endpoint = aws_eks_cluster.this.endpoint
        oidc_url = aws_eks_cluster.this.identity[0].oidc[0].issuer
        oidc_arn = aws_iam_openid_connect_provider.kubernetes.arn
        security_group = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
        nodegroup_name = aws_eks_node_group.this.node_group_name
    }
}
