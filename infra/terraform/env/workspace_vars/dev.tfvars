env                = "dev"
vpc_cidr           = "10.10.0.0/16"
public_subnet_cidr = "10.10.1.0/24"
app_subnet_cidr    = "10.10.2.0/24"
db_subnet_cidr     = "10.10.3.0/24"

sg_roles           = ["lb", "app", "db", "consul", "jenkins"]
sg_rules = {
  lb_http           = { sg = "lb", port = 80, protocol = "tcp", cidr = "0.0.0.0/0", description = "HTTP from the internet" }
  app_from_lb       = { sg = "app", port = 8000, protocol = "tcp", source_sg = "lb", description = "App port from the lb" }
  db_from_app       = { sg = "db", port = 5432, protocol = "tcp", source_sg = "app", description = "Postgres from the app" }
  app_gossip_tcp    = { sg = "app", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  app_gossip_udp    = { sg = "app", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  db_gossip_tcp     = { sg = "db", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  db_gossip_udp     = { sg = "db", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  consul_gossip_tcp = { sg = "consul", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  consul_gossip_udp = { sg = "consul", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  consul_rpc        = { sg = "consul", port = 8300, protocol = "tcp", cidr = "vpc", description = "Consul RPC" }
  consul_https      = { sg = "consul", port = 8501, protocol = "tcp", cidr = "vpc", description = "Consul HTTPS API" }
}

project           = "d53"
ami_filter_owners = ["self"]

lb_ami_filter_name      = "d53-lb-*"
lb_instance_type        = "t3.micro"
lb_security_group_ids   = []
lb_iam_instance_profile = null


app_ami_filter_name      = "d53-app-*"
app_instance_type        = "t3.micro"
app_security_group_ids   = []
app_iam_instance_profile = null


db_ami_filter_name      = "d53-db-*"
db_instance_type        = "t3.micro"
db_security_group_ids   = []
db_iam_instance_profile = null


consul_ami_filter_name      = "d53-consul-*"
consul_instance_type        = "t3.micro"
consul_security_group_ids   = []
consul_iam_instance_profile = null
