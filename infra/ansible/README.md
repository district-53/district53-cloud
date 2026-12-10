# Ansible

Configures all servers of an environment and deploys the app. Run by the Jenkins `config` job.

```text
ansible/
├── site.yml                        the playbook (order below)
├── ansible.cfg                     user ansible, default inventory dev
├── inventories/
│   └── dev/
│       ├── aws_ec2.yml             dynamic inventory: running EC2 with tags Project=district53, Env=dev
│       └── group_vars/all.yml      everything that differs per env: region, CIDR, domain, bucket
├── group_vars/                     the same for every env
│   ├── all/vars.yml                app port, db names, secrets from d53_secrets
│   └── app.yml db.yml lb.yml consul.yml    Datadog checks per group
└── roles/  common  consul  db  app  lb  datadog
```

Servers are grouped by their `Role` tag: `lb`, `app`, `db`, `consul`.
Ansible connects with SSH to the private IPs over the VPC peering, as user `ansible`
(the key is baked into the AMIs by Packer).

## site.yml, in order

| Play | Hosts | Roles | Does |
|---|---|---|---|
| Load secrets | all | | reads `d53/<env>/app` from Secrets Manager into `d53_secrets` and checks every key is set |
| Common | all | `common`, `consul` | SSH hardening, firewall, Consul (server on `consul`, clients elsewhere, ACL + TLS) |
| Database | db | `db` | PostgreSQL, `hall` database and user, access only from the app servers |
| App servers | app | `app` | app code, venv, `app.env`, systemd `hall` service, first seed |
| Load balancer | lb | `lb` | Nginx `least_conn` to the app servers, HTTPS with certbot |
| Datadog | all | `datadog` | Datadog agent: logs, metrics, PostgreSQL check |

The app code is not in this repo: the `config` job clones district53-local (`APP_BRANCH`) into
`app-repo/`, and the `app` role copies `app-repo/app/` to `/opt/hall`.

## Secrets

All secrets are in AWS Secrets Manager `d53/<env>/app`, never in git:
`db_password`, `secret_key`, `consul_*` (gossip key, 2 tokens, CA, server cert and key), `datadog_api_key`, `datadog_pg_password`.
To add one: add the key to the secret, map it in `group_vars/all/vars.yml`, add it to the check in `site.yml`.

## Run

**Normal way:** Jenkins `config` job, `ENV=dev`, `APP_BRANCH=main`.
Stages: Syntax → Show Inventory → Ping → App code → Run. A second run should show almost only `ok`.

**New environment:** copy `inventories/dev/` to `inventories/<env>/` and change the values.

## Useful checks (on a server, through SSM)

```bash
sudo journalctl -u hall -n 50 --no-pager     # app logs
consul members                                # Consul cluster
sudo -u postgres psql -d hall                 # database (on db)
sudo ufw status                               # firewall
```
