# make plan   -> dev
# make plan ENV=stage  -> stage

ENV ?= dev

plan:
	terraform workspace select $(ENV)
	terraform plan -var-file=workspace_vars/$(ENV).tfvars -out=$(ENV).tfplan

apply:
	terraform apply $(ENV).tfplan