resource "aws_s3_bucket" "receipts" {
  bucket = "${var.project}-${var.environment}-payment-receipts"

  tags = {
    Name        = "${var.project}-${var.environment}-payment-receipts"
    Description = "Storage for payment receipt PDFs"
    DataClass   = "financial"
  }
}

resource "aws_s3_bucket_versioning" "receipts" {
  bucket = aws_s3_bucket.receipts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "receipts" {
  bucket = aws_s3_bucket.receipts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.receipts.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_kms_key" "receipts" {
  description             = "KMS key for payment receipt encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name = "${var.project}-${var.environment}-receipts-key"
  }
}

resource "aws_kms_alias" "receipts" {
  name          = "alias/${var.project}-${var.environment}-receipts"
  target_key_id = aws_kms_key.receipts.key_id
}

resource "aws_s3_bucket_public_access_block" "receipts" {
  bucket = aws_s3_bucket.receipts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "receipts" {
  bucket = aws_s3_bucket.receipts.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    filter {
      prefix = "receipts/"
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    noncurrent_version_transition {
      noncurrent_days = 7
      storage_class   = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = 365
    }
  }

  rule {
    id     = "expire-incomplete-uploads"
    status = "Enabled"

    filter {
      prefix = ""
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_logging" "receipts" {
  bucket = aws_s3_bucket.receipts.id

  target_bucket = aws_s3_bucket.data.id
  target_prefix = "logs/receipts/"
}

resource "aws_iam_policy" "receipt_writer" {
  name        = "${var.project}-${var.environment}-receipt-writer"
  description = "Allows the application to write and read payment receipts"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowReceiptOperations"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.receipts.arn,
          "${aws_s3_bucket.receipts.arn}/*"
        ]
      },
      {
        Sid    = "AllowKMSForReceipts"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = [
          aws_kms_key.receipts.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_receipts" {
  role       = aws_iam_role.ecs_task.name
  policy_arn = aws_iam_policy.receipt_writer.arn
}
