output "sg_ids" {
  value = { for role, sg in aws_security_group.role : role => sg.id }
}