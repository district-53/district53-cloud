# Terraform

Three roots, each with its own state, and four shared modules.

```text
terraform/
├── account-setup/   once per account: IAM, state buckets, budget, secrets   eu-north-1
├── jenkins_setup/   Jenkins EC2 + mgmt VPC with a NAT instance                eu-central-1
├── env/             one environment per workspace (dev)                      eu-north-1
└── modules/
    ├── network/     VPC, public/app/db subnets, route tables, NAT instance
    ├── security/    a security group per role, rules from a map
    ├── instance/    EC2 servers of one role, spot or on-demand
    └── s3_bucket/   private, versioned bucket
```

Every root has the same files: `versions.tf` (Terraform, providers, backend), `providers.tf`,
`variables.tf`, `outputs.tf`, then one file per topic.

| Root | State | Run from |
|---|---|---|
| `account-setup` | `d53-tfstate-…/account-setup/` | your PC, admin |
| `jenkins_setup` | `d53-jenkins-tfstate-…/jenkins-setup/` | your PC, admin |
| `env` | `d53-tfstate-…/env/<workspace>/` | Jenkins `infra` job (or your PC) |

Requirements: Terraform 1.15+, AWS CLI 2.32+ (`aws login`).

## account-setup

| File | What |
|---|---|
| `iam_team.tf` | users from `var.team`, groups `engineers` (read-only, SSM sessions) and `admins` |
| `iam_jenkins.tf` | role `d53-jenkins`: EC2, S3, IAM, SSM, read `d53/*` secrets |
| `state_buckets.tf` | S3 buckets for the Terraform state, versioned |
| `budget.tf` | `d53-monthly`: $60/month, e-mail at 50%, 80% and 100% |
| `secrets.tf` | `d53/jenkins` and `d53/<env>/app`: only the containers, values are set by hand |

**Add or remove a team member:** edit `team` in `variables.tf`, then apply.
**First password of a new user** (PowerShell): `(terraform output -json password | ConvertFrom-Json).<user_name>`

## jenkins_setup

Jenkins (`c7i-flex.large`) in a private subnet of the mgmt VPC, internet through a NAT instance, no open ports.
```bash
cd infra/terraform/jenkins_setup
terraform init && terraform apply
terraform output jenkins_instance_id
```
Then bootstrap Jenkins: [infra/jenkins/README.md](../jenkins/README.md).

## env

| File | What |
|---|---|
| `main.tf` | network, security groups, pictures bucket; SSH from Jenkins and Consul gossip for every role |
| `servers.tf` | the servers, one `instance` module per role from `var.instances` |
| `lb.tf` | Elastic IP of the lb and the Cloudflare DNS record |
| `peering.tf` | VPC peering to the mgmt VPC in eu-central-1 (`aws.mgmt` provider) |
| `iam.tf` | role of the servers: SSM, the pictures bucket |
| `workspace_vars/<env>.tfvars` | CIDRs, domain, `instances`, extra `sg_rules` |

**Normal way:** Jenkins `infra` job, `ENV=dev`, `ACTION=plan` / `apply` / `stop` / `start`.

**From your PC** (needs the Cloudflare token, read it from Secrets Manager, never type it):
```powershell
$env:CLOUDFLARE_API_TOKEN = (aws secretsmanager get-secret-value --region eu-north-1 --secret-id d53/jenkins --query SecretString --output text | ConvertFrom-Json).cloudflare_api_token
cd infra/terraform/env
terraform init
make plan          # or: make plan ENV=stage
make apply
Remove-Item Env:CLOUDFLARE_API_TOKEN
```

**New environment (`stage`):** copy `dev.tfvars` with new CIDRs, add `stage` to `envs` in account-setup
(creates `d53/stage/app`), fill the secret, `terraform workspace new stage`, and add `inventories/stage/` in Ansible.

## Rules

- `terraform fmt -recursive` before every commit.
- Renaming a resource or module: add a `moved` block, so Terraform doesn't recreate it.
- A plan that replaces `db` loses the database: stop and ask the team.
