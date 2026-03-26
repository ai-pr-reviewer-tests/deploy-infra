resource "aws_db_instance" "read_replica" {
  identifier     = "${var.project}-${var.environment}-replica"
  instance_class = var.replica_instance_class

  replicate_source_db = aws_db_instance.main.identifier
  storage_encrypted   = true
  kms_key_id          = aws_db_instance.main.kms_key_id

  vpc_security_group_ids = [
    aws_security_group.rds.id,
    aws_security_group.rds_replica.id,
  ]

  availability_zone       = var.availability_zones[0]
  backup_retention_period = 0
  skip_final_snapshot     = true

  performance_insights_enabled = true
  monitoring_interval          = 60
  monitoring_role_arn          = aws_iam_role.rds_monitoring.arn

  parameter_group_name = aws_db_parameter_group.replica.name

  tags = {
    Name    = "${var.project}-${var.environment}-read-replica"
    Purpose = "reporting-queries"
  }
}

resource "aws_db_parameter_group" "replica" {
  name   = "${var.project}-${var.environment}-replica-params"
  family = "mysql8.0"

  parameter {
    name  = "read_only"
    value = "1"
  }

  parameter {
    name  = "long_query_time"
    value = "2"
  }

  parameter {
    name  = "slow_query_log"
    value = "1"
  }

  parameter {
    name  = "max_connections"
    value = "200"
  }

  tags = {
    Name = "${var.project}-${var.environment}-replica-params"
  }
}

resource "aws_security_group" "rds_replica" {
  name_prefix = "${var.project}-rds-replica-"
  description = "Additional security group for RDS read replica"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "MySQL from ECS tasks"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_tasks.id]
  }

  tags = {
    Name = "${var.project}-${var.environment}-rds-replica-sg"
  }
}

resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project}-${var.environment}-rds-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_route53_record" "read_replica" {
  zone_id = var.private_hosted_zone_id
  name    = "db-replica.${var.environment}.${var.project}.internal"
  type    = "CNAME"
  ttl     = 60
  records = [aws_db_instance.read_replica.address]
}
