resource "aws_cloudwatch_log_group" "prometheus" {
  name              = var.prometheus_log_group_name
  retention_in_days = var.prometheus_log_retention_days

  tags = var.tags
}

resource "aws_prometheus_workspace" "this" {
  alias = var.prometheus_workspace_alias

  logging_configuration {
    log_group_arn = "${aws_cloudwatch_log_group.prometheus.arn}:*"
  }

  tags = var.tags
}

resource "aws_prometheus_scraper" "this" {
  source {
    eks {
      cluster_arn = var.cluster_arn
      subnet_ids  = var.observability_subnet_ids
    }
  }

  destination {
    amp {
      workspace_arn = aws_prometheus_workspace.this.arn
    }
  }

  scrape_configuration = templatefile("${path.module}/templates/scrape-config.yaml", {
    scrape_interval = var.scrape_interval
  })

  tags = var.tags
}
