# Packer - AWS AMIs for district53

```text
Ubuntu 26.04 (Canonical) -> d53-base --> d53-lb
                                     |-> d53-app
                                     |-> d53-db
```

## Requirements

- Packer
- AWS CLI v2
- AWS account with access to EC2 in `eu-north-1`
- Git (for the `Git Commit` tag)


## 1 AWS access

Log in with your profile and check access:

```powershell
aws login --profile d53
aws sts get-caller-identity --profile d53
```
If Packer says `No valid credential sources found`, export temporary credentials to the current PowerShell session:

```powershell
aws configure export-credentials --profile d53 --format powershell | Invoke-Expression
```

The credentials are temporary. If you see `ExpiredToken`, log in and export again.

## 2 Variables

| Variable              | Default            | Description                          |
|-----------------------|--------------------|--------------------------------------|
| `region`              | `eu-north-1`       | AWS region for the build and the AMI |
| `instance_type`       | `t3.small`         | instance type for the build only     |
| `environment`         | `dev`              | value for the `Environment` tag      |
| `git_commit`          | `unknown`          | value for the `Git Commit` tag       |
| `ansible_pubkey_file` | `keys/ansible.pub` | public key for the ansible user      |

Change a value with `-var`, for example: `-var "environment=stage"`.

## 3 Tags

Every AMI has these tags:

| Tag           | Example       |
|---------------|---------------|
| `Name`        | `d53-app`     |
| `Role`        | `app`         |
| `Environment` | `dev`         |
| `Build Date`  | `2026-12-03`  |
| `Git Commit`  | `a3f9c21`     |
| `Project`     | `district53`  |
| `ManagedBy`   | `Packer`      |

AMI names: `d53-<role>-YYYYMMDD-hhmm`.

## 4 Build

Run from the `packer` folder.

```powershell
./packer init .
./packer validate .
```

Build one template at a time with `-only`. **Build `base` first**: `lb`, `app` and `db` use the newest `d53-base-*` AMI.

```powershell
./packer build -only="base.*" -var "environment=dev" -var "git_commit=$(git rev-parse --short HEAD)" .
./packer build -only="lb.*"   -var "environment=dev" -var "git_commit=$(git rev-parse --short HEAD)" .
./packer build -only="app.*"  -var "environment=dev" -var "git_commit=$(git rev-parse --short HEAD)" .
./packer build -only="db.*"   -var "environment=dev" -var "git_commit=$(git rev-parse --short HEAD)" .
```

- Do not run `packer build .` without `-only` — it builds all templates at the same time,
 and `lb`/`app`/`db` will not wait for the new `d53-base`.

- Commit your changes before the build, so the `Git Commit` tag shows the real code of the image.

Detailed logs:

```powershell
$env:PACKER_LOG=1; $env:PACKER_LOG_PATH="packer.log"
./packer build -only="base.*" .
```

## 5 Check the result

AWS Console -> EC2 -> **AMIs** -> **Owned by me** (region **eu-north-1**).

Or with AWS CLI:

```powershell
aws ec2 describe-images --region eu-north-1 --owners self --filters "Name=name,Values=d53-*" --query "sort_by(Images,&CreationDate)[].[Name,ImageId,CreationDate]" --output table
```

## 6 Use the AMIs in Terraform

Terraform finds the AMI with the `aws_ami` data source. The filter must match the AMI name and tags from Packer.

```hcl
provider "aws" {
  region = var.region # the same region as in Packer
}

data "aws_ami" "app" {
  owners      = ["self"]
  most_recent = true

  filter {
    name   = "name"
    values = ["d53-app-*"]
  }

  filter {
    name   = "tag:Environment"
    values = [var.environment]
  }
}

resource "aws_instance" "app" {
  count         = var.app_count
  ami           = data.aws_ami.app.id
  instance_type = var.app_instance_type # the real server size is set here, not in Packer

  tags = {
    Name        = "d53-app${count.index + 1}"
    Role        = "app"
    Environment = var.environment
  }
}
```

Use the same pattern for `lb` (`d53-lb-*`) and `db` (`d53-db-*`).

Notes:

- **New AMI = new instance.** With `most_recent = true`, after a new Packer build `terraform plan` will replace the instance.
  This is fine for `app` and `lb`. For `db` keep the data on a separate EBS volume, or ignore AMI changes:

  ```hcl
  lifecycle {
    ignore_changes = [ami]
  }
  ```

## 7 Delete old AMIs

Every build creates a new AMI and EBS snapshot. Snapshots cost money while they exist.

1. EC2 -> **AMIs** -> select the old AMI -> **Deregister AMI**.
2. EC2 -> **Snapshots** -> delete the snapshot of this AMI (deregister does not delete it).
