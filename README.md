# district53-cloud

Where **Hall of Tourneys** runs: AWS infrastructure, server images, configuration and CI/CD for the
[district53-local](https://github.com/district-53/district53-local) app.

Live app: **https://district53.pp.ua**

## What's in the repo

| Folder | What it is | README |
|---|---|---|
| `infra/terraform/` | AWS: account setup, Jenkins, environments, modules | [terraform](infra/terraform/README.md) |
| `infra/packer/` | AMIs: `base`, `lb`, `app`, `db` | [packer](infra/packer/README.md) |
| `infra/ansible/` | configures the servers and deploys the app | [ansible](infra/ansible/README.md) |
| `infra/jenkins/` | Jenkins: bootstrap playbook, JCasC, the 3 pipelines | [jenkins](infra/jenkins/README.md) |
| `bots/jira-report/` | daily Jira report to Discord (GitHub Actions) | [bot](bots/jira-report/README.md) |
| `.github/` | linters, gitleaks, PR template | |

## Architecture

```text
 Users ──HTTPS──> Cloudflare DNS (district53.pp.ua)
                        │
 eu-north-1             ▼                                         eu-central-1
┌───────────────── dev VPC 10.10.0.0/16 ─────────────────┐       ┌──── mgmt VPC 10.0.0.0/16 ────┐
│ public  lb (Nginx, certbot) + Elastic IP, NAT           │       │ Jenkins (no open ports)       │
│ app     app-1, app-2 (Flask, gunicorn), consul          │◄─────►│ NAT                           │
│ db      PostgreSQL                                      │ VPC   │ reached with an SSM tunnel    │
└────────────────────────────────────────────────────────┘ peering└───────────────────────────────┘
 S3: pictures, Terraform state    Secrets Manager: d53/jenkins, d53/dev/app    Datadog: logs and metrics
```

- Every server is created by Terraform from our modules, from AMIs built by Packer.
- Jenkins is in another region, so it doesn't use the 8 vCPU quota of `eu-north-1`.
- `lb`, `app` and `consul` are spot instances; `db` is on-demand.
- No secrets in git or in the Terraform state: they are in Secrets Manager.

## Bring it up (in this order)

| # | Step | How | Where |
|---|---|---|---|
| 1 | Account: IAM, state buckets, budget, secrets | `terraform apply` in `infra/terraform/account-setup` | your PC, admin |
| 2 | Fill the secrets `d53/jenkins` and `d53/<env>/app` | AWS console or CLI | your PC |
| 3 | Jenkins and the mgmt network | `terraform apply` in `infra/terraform/jenkins_setup` | your PC, admin |
| 4 | Install and configure Jenkins | bootstrap over SSM | [jenkins README](infra/jenkins/README.md) |
| 5 | dev network only (Packer builds inside it) | `terraform apply -target=module.network -var-file=workspace_vars/dev.tfvars` in `infra/terraform/env` | your PC |
| 6 | Build the AMIs | Jenkins `packer` job | Jenkins |
| 7 | Servers, DNS, peering | Jenkins `infra` job, `apply` | Jenkins |
| 8 | Configure the servers, deploy the app | Jenkins `config` job | Jenkins |

Day to day you only run `config` (new app code) and `infra` (infra changes, `stop`/`start`).

## Contributing

Branches, commits and PRs: [CONTRIBUTING.md](CONTRIBUTING.md).
