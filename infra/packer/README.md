# Packer

AMIs for every server. Normally built by the Jenkins `packer` job.

```text
Ubuntu 26.04 (Canonical) -> d53-base --> d53-lb    (Nginx)
                                     |-> d53-app   (hall user, python3-venv)
                                     |-> d53-db    (PostgreSQL 18)
d53-base itself is used by the consul server.
```

```text
packer/
├── plugins.pkr.hcl      amazon plugin
├── variables.pkr.hcl    variables and tags
├── sources.pkr.hcl      one shared amazon-ebs source (region, subnet, SSH)
├── base.pkr.hcl  lb.pkr.hcl  app.pkr.hcl  db.pkr.hcl    one build per image
├── keys/ansible.pub     public key of the ansible user
└── scripts/
    ├── 01..07-*.sh      base image, in order
    ├── roles/<role>.sh  what each role image adds
    └── 99-cleanup.sh    last step of every image
```

The build instance runs in `d53-dev-app` (eu-north-1): private, internet through the NAT,
SSH only from Jenkins (`10.0.2.0/24`) over the VPC peering. **dev must be running** while you build.

## Build (Jenkins)

`packer` job: tick the images, `ACTION=build`. `base` is built first (also when no base exists yet).

## Build by hand

From `infra/packer`, with AWS access (`aws login --profile d53`):
```bash
packer init .
packer validate .
packer build -only='base.*' -var "git_commit=$(git rev-parse --short HEAD)" .
packer build -only='app.*'  -var "git_commit=$(git rev-parse --short HEAD)" .
```
Always use `-only`: without it all images build at once, and `lb`/`app`/`db` don't wait for the new base.

## Tags and names

AMI name: `d53-<role>-YYYYMMDD-hhmm`. Tags: `Name`, `Role`, `Env`, `Project`, `ManagedBy`, `BuildDate`, `GitCommit`.
Terraform picks the newest AMI by name (`ami` in `workspace_vars/<env>.tfvars`) and ignores AMI changes on existing servers.

## Delete old AMIs

Each build adds an AMI and a snapshot that costs money:
EC2 → AMIs → **Deregister**, then EC2 → Snapshots → delete its snapshot.
