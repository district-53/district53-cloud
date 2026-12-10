data "aws_vpc" "mgmt" {
  provider = aws.mgmt

  filter {
    name   = "tag:Name"
    values = ["d53-mgmt-vpc"]
  }
}

data "aws_route_table" "mgmt_app" {
  provider = aws.mgmt

  filter {
    name   = "tag:Name"
    values = ["d53-mgmt-app-rt"]
  }
}

resource "aws_vpc_peering_connection" "mgmt" {
  vpc_id      = module.network.vpc_id
  peer_vpc_id = data.aws_vpc.mgmt.id
  peer_region = var.mgmt_region

  tags = { Name = "${local.name_prefix}-mgmt" }
}

resource "aws_vpc_peering_connection_accepter" "mgmt" {
  provider = aws.mgmt

  vpc_peering_connection_id = aws_vpc_peering_connection.mgmt.id
  auto_accept               = true

  tags = { Name = "${local.name_prefix}-mgmt" }
}

resource "aws_route" "to_mgmt" {
  for_each = {
    public = module.network.public_route_table_id
    app    = module.network.app_route_table_id
    db     = module.network.db_route_table_id
  }

  route_table_id            = each.value
  destination_cidr_block    = data.aws_vpc.mgmt.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.mgmt.vpc_peering_connection_id
}

resource "aws_route" "mgmt_to_env" {
  provider = aws.mgmt

  route_table_id            = data.aws_route_table.mgmt_app.id
  destination_cidr_block    = module.network.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.mgmt.vpc_peering_connection_id
}