# The network's contract: what other stacks may rely on, published at
# well-known names. Read it with the network-lookup module.
locals {
  published = {
    vpc_id              = aws_vpc.this.id
    public_subnet_ids   = join(",", aws_subnet.public[*].id)
    private_subnet_ids  = join(",", aws_subnet.private[*].id)
    database_subnet_ids = join(",", aws_subnet.database[*].id)
    alb_sg_id           = aws_security_group.alb.id
    app_sg_id           = aws_security_group.app.id
    data_sg_id          = aws_security_group.data.id
  }
}

resource "aws_ssm_parameter" "published" {
  for_each = local.published

  name  = "${var.parameter_path}/${each.key}"
  type  = endswith(each.key, "_ids") ? "StringList" : "String"
  value = each.value
}
