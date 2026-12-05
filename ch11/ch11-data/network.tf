data "aws_vpc" "main" {
  tags = {
    Name = var.vpc_name
  }
}

data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Tier = "database"
  }
}

# Security groups created in Chapter 5. The "db" group already allows
# PostgreSQL from anything in the "app" group.
data "aws_security_group" "app" {
  vpc_id = data.aws_vpc.main.id
  name   = "${var.vpc_name}-app"
}

data "aws_security_group" "db" {
  vpc_id = data.aws_vpc.main.id
  name   = "${var.vpc_name}-db"
}
