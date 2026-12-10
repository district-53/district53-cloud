resource "aws_eip" "lb" {
  domain   = "vpc"
  instance = module.servers["lb"].ids[0]

  tags = { Name = "${local.name_prefix}-lb" }
}

resource "cloudflare_dns_record" "lb" {
  zone_id = var.cloudflare_zone_id
  name    = var.domain
  type    = "A"
  content = aws_eip.lb.public_ip
  ttl     = 300
  proxied = false
}