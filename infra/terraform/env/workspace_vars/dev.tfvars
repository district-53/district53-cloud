env                = "dev"
vpc_cidr           = "10.10.0.0/16"
public_subnet_cidr = "10.10.1.0/24"
app_subnet_cidr    = "10.10.2.0/24"
db_subnet_cidr     = "10.10.3.0/24"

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