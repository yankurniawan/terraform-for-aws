# The groups depend on nothing; the rules depend on both groups.
# Needs a default VPC; if your account has none, point vpc_id at any VPC.
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "app" {
  name   = "tfaws-ch23-app"
  vpc_id = data.aws_vpc.default.id
}

resource "aws_security_group" "db" {
  name   = "tfaws-ch23-db"
  vpc_id = data.aws_vpc.default.id
}

# Contrived, to make each group refer to the other.
resource "aws_vpc_security_group_ingress_rule" "app_from_db" {
  security_group_id            = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  referenced_security_group_id = aws_security_group.db.id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.app.id
}
