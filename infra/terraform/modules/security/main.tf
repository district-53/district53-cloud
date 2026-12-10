resource "aws_security_group" "role" {
  for_each = toset(var.roles)

  name        = "${var.name_prefix}-${each.key}"
  description = "${each.key} security group"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name_prefix}-${each.key}" }
}

# Trivy AVD-AWS-0104 (egress to anywhere): servers need apt, pip, S3, SSM and Datadog
#trivy:ignore:AVD-AWS-0104
resource "aws_vpc_security_group_egress_rule" "all" {
  for_each = aws_security_group.role

  security_group_id = each.value.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound"
}

resource "aws_vpc_security_group_ingress_rule" "rule" {
  for_each = var.rules

  security_group_id            = aws_security_group.role[each.value.sg].id
  referenced_security_group_id = each.value.source_sg == null ? null : aws_security_group.role[each.value.source_sg].id
  cidr_ipv4                    = each.value.cidr == "vpc" ? var.vpc_cidr : each.value.cidr
  ip_protocol                  = each.value.protocol
  from_port                    = each.value.port
  to_port                      = each.value.port
  description                  = each.value.description
}
