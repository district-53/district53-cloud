resource "aws_eip" "lb" {
  domain   = "vpc"
  instance = module.instance["lb"].ids[0]

  tags = { Name = "d53-${var.env}-lb" }
}

output "lb_public_ip" {
  value = aws_eip.lb.public_ip
}
