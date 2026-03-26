############################################
# Secrets Manager secret (db creds)
############################################

resource "aws_secretsmanager_secret" "lochearn_db_secret01" {
  name                    = "lab/rds/mysql"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "lochearn_db_secret_version01" {
  secret_id = aws_secretsmanager_secret.lochearn_db_secret01.id

  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    host     = aws_db_instance.lochearn_rds01.address
    port     = aws_db_instance.lochearn_rds01.port
    dbname   = var.db_name
  })
}
