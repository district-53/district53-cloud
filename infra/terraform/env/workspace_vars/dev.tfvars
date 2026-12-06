env                = "dev"
vpc_cidr           = "10.10.0.0/16"
public_subnet_cidr = "10.10.1.0/24"
app_subnet_cidr    = "10.10.2.0/24"
db_subnet_cidr     = "10.10.3.0/24"
domain             = "district53.pp.ua"
cloudflare_zone_id = "9d52453b0e81f9ad41d6fe97957a92d9"

sg_roles = ["lb", "app", "db", "consul"]
sg_rules = {
  lb_http           = { sg = "lb", port = 80, protocol = "tcp", cidr = "0.0.0.0/0", description = "HTTP from the internet" }
  lb_https          = { sg = "lb", port = 443, protocol = "tcp", cidr = "0.0.0.0/0", description = "HTTPS from the internet" }
  app_from_lb       = { sg = "app", port = 8000, protocol = "tcp", source_sg = "lb", description = "App port from the lb" }
  db_from_app       = { sg = "db", port = 5432, protocol = "tcp", source_sg = "app", description = "Postgres from the app" }
  lb_gossip_tcp     = { sg = "lb", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  lb_ssh            = { sg = "lb", port = 22, protocol = "tcp", cidr = "10.0.2.0/24", description = "SSH from Jenkins (Ansible)" }
  app_ssh           = { sg = "app", port = 22, protocol = "tcp", cidr = "10.0.2.0/24", description = "SSH from Jenkins (Ansible)" }
  db_ssh            = { sg = "db", port = 22, protocol = "tcp", cidr = "10.0.2.0/24", description = "SSH from Jenkins (Ansible)" }
  lb_gossip_udp     = { sg = "lb", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  app_gossip_tcp    = { sg = "app", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  app_gossip_udp    = { sg = "app", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  db_gossip_tcp     = { sg = "db", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  db_gossip_udp     = { sg = "db", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  consul_ssh        = { sg = "consul", port = 22, protocol = "tcp", cidr = "10.0.2.0/24", description = "SSH from Jenkins (Ansible)" }
  consul_gossip_tcp = { sg = "consul", port = 8301, protocol = "tcp", cidr = "vpc", description = "Consul gossip" }
  consul_gossip_udp = { sg = "consul", port = 8301, protocol = "udp", cidr = "vpc", description = "Consul gossip" }
  consul_rpc        = { sg = "consul", port = 8300, protocol = "tcp", cidr = "vpc", description = "Consul RPC" }
  consul_https      = { sg = "consul", port = 8501, protocol = "tcp", cidr = "vpc", description = "Consul HTTPS API" }
}

instances = {
  lb     = { count = 1, ami = "d53-lb-*", type = "t3.micro", subnet = "public", spot = true }
  app    = { count = 2, ami = "d53-app-*", type = "t3.micro", subnet = "app", spot = true }
  db     = { count = 1, ami = "d53-db-*", type = "t3.small", subnet = "db", spot = false }
  consul = { count = 1, ami = "d53-base-*", type = "t3.micro", subnet = "app", spot = true }
}
