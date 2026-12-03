plan:
	terraform workspace select dev
	terraform plan -var-file=workspace_vars/dev.tfvars -out=dev.tfplan

apply:
	terraform apply dev.tfplan