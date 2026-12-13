env                = "dev"
vpc_cidr           = "10.10.0.0/16"
public_subnet_cidr = "10.10.1.0/24"
app_subnet_cidr    = "10.10.2.0/24"
db_subnet_cidr     = "10.10.3.0/24"
domain             = "district53.pp.ua"
cloudflare_zone_id = "9d52453b0e81f9ad41d6fe97957a92d9"

instances = {
  lb     = { count = 1, ami = "d53-lb-*", type = "t3.micro", subnet = "public", spot = false }
  app    = { count = 2, ami = "d53-app-*", type = "t3.micro", subnet = "app", spot = true }
  db     = { count = 1, ami = "d53-db-*", type = "t3.small", subnet = "db", spot = false, backup = true }
  consul = { count = 1, ami = "d53-base-*", type = "t3.micro", subnet = "app", spot = false }
}

# Only the special rules
sg_rules = {
  lb_http      = { sg = "lb", port = 80, protocol = "tcp", cidr = "0.0.0.0/0", description = "HTTP from the internet" }
  lb_https     = { sg = "lb", port = 443, protocol = "tcp", cidr = "0.0.0.0/0", description = "HTTPS from the internet" }
  app_from_lb  = { sg = "app", port = 8000, protocol = "tcp", source_sg = "lb", description = "App port from the lb" }
  db_from_app  = { sg = "db", port = 5432, protocol = "tcp", source_sg = "app", description = "Postgres from the app" }
  consul_rpc   = { sg = "consul", port = 8300, protocol = "tcp", cidr = "vpc", description = "Consul RPC" }
  consul_https = { sg = "consul", port = 8501, protocol = "tcp", cidr = "vpc", description = "Consul HTTPS API" }
}
