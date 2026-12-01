# The private subnets span two Availability Zones for the primary and standby.
resource "aws_db_subnet_group" "collably-db-subnet-group" {
  name       = "main"
  subnet_ids = [aws_subnet.collably-private-db-a.id, aws_subnet.collably-private-db-b.id]

  tags = {
    Name = "collably DB subnet group"
  }
}

resource "aws_db_instance" "collably-postgres" {
  identifier                      = "collably-postgres"
  db_name                         = "collably"
  engine                          = "postgres"
  engine_version                  = "18.6"
  instance_class                  = "db.t3.micro"
  username                        = "foo"
  allocated_storage               = 20
  max_allocated_storage           = 100
  backup_retention_period         = 7
  multi_az                        = true
  db_subnet_group_name            = aws_db_subnet_group.collably-db-subnet-group.name
  publicly_accessible             = false
  storage_encrypted               = true
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  # RDS generates and rotates the admin password in Secrets Manager.
  manage_master_user_password = true
  vpc_security_group_ids      = [aws_security_group.collably-postgres.id]
  # Disposable  teardown discards the database without a final snapshot.
  skip_final_snapshot = true

}

