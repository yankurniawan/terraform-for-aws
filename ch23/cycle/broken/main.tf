# Each group allows traffic from the other, so each needs the other's ID
# before it can be created. terraform validate reports a cycle.
# Planning needs a default VPC; if your account has none, point vpc_id
# at any VPC.
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "app" {
  name   = "tfaws-ch23-app"
  vpc_id = data.aws_vpc.default.id

  # Contrived, to make each group refer to the other.
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.db.id]
  }
}

resource "aws_security_group" "db" {
  name   = "tfaws-ch23-db"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }
}
