# IAM role for Acme Analytics — external data partner
# They need access to ingest payment analytics data

resource "aws_iam_role" "external_partner_acme" {
  name = "${var.project}-${var.environment}-external-acme"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.acme_partner_account_id}:root"
        }
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.acme_external_id
          }
        }
      }
    ]
  })

  tags = {
    Partner = "acme-analytics"
    Purpose = "data-ingestion"
  }
}

resource "aws_iam_role_policy" "external_partner_acme" {
  name = "acme-partner-access"
  role = aws_iam_role.external_partner_acme.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3Access"
        Effect = "Allow"
        Action = [
          "s3:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "EC2Access"
        Effect = "Allow"
        Action = [
          "ec2:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:*",
          "logs:*"
        ]
        Resource = "*"
      }
    ]
  })
}
