data "aws_db_subnet_group" "existing" {
  name = "cloudnative-eks-rds-subnet-group"
}

data "aws_security_group" "existing" {
  id = "sg-038e09da4af5afb6c"
}

resource "aws_db_instance" "mysql" {
  identifier = "cloudnative-product-db"

  engine         = "mysql"
  engine_version = "8.4.8"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "productdb"
  username = "admin"

  manage_master_user_password = true

  db_subnet_group_name   = data.aws_db_subnet_group.existing.name
  vpc_security_group_ids = [data.aws_security_group.existing.id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 1
  deletion_protection     = false
  skip_final_snapshot     = true

  auto_minor_version_upgrade = true

  tags = {
    Name = "cloudnative-product-db"
  }
}

output "address" {
  value = aws_db_instance.mysql.address
}

output "port" {
  value = aws_db_instance.mysql.port
}

output "master_user_secret_arn" {
  value = aws_db_instance.mysql.master_user_secret[0].secret_arn
}