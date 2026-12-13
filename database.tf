resource "aws_db_subnet_group" "postgres" {
  name        = "${var.name_prefix}-rds-subnet-group"
  description = "Private subnets across two Availability Zones for RDS PostgreSQL"
  subnet_ids  = [aws_subnet.rds_a.id, aws_subnet.rds_b.id]

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-subnet-group"
    Tier = "database"
  })
}

resource "aws_db_instance" "rds_instace" {
  allocated_storage       = 10
  db_name                 = "incident_lifecycle_manager"
  engine                  = "postgres"
  engine_version          = "18"
  instance_class          = "db.t3.micro"
  username                = var.db_username
  password                = var.db_password
  parameter_group_name    = "default.postgres18"
  skip_final_snapshot     = true
  db_subnet_group_name    = aws_db_subnet_group.postgres.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  publicly_accessible     = false
  storage_encrypted       = true
  deletion_protection     = false
  backup_retention_period = 7
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-postgres"
    Tier = "database"
  })
}
