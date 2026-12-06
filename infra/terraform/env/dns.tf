resource "cloudflare_dns_record" "lb" {
  zone_id = var.cloudflare_zone_id
  name    = var.domain
  type    = "A"
  content = aws_eip.lb.public_ip
  ttl     = 300
  proxied = false
}
