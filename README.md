## IAM access (account-setup)
### What is created

| Resource | Name | Permissions |
|---|---|---|
| IAM group | `engineers` | ReadOnlyAccess, SignInLocalDevelopmentAccess, IAMUserChangePassword, SSM sessions (start/terminate) |
| IAM group | `admins` | AdministratorAccess |
| IAM users | from `var.team` | console password, must change it on first login |
| IAM role + instance profile | `d53-jenkins` | AmazonEC2FullAccess, IAMFullAccess, AmazonS3FullAccess, AmazonSSMManagedInstanceCore |

### Add or remove a team member

Edit `var.team` in `variables.tf`. Key = user name, value = list of groups

Allowed groups: `engineers`, `admins`. To remove a user, delete the line.

### USE

```bash
terraform init
terraform validate
terraform plan
```

### Get the first password

PowerShell:
```powershell
(terraform output -json password | ConvertFrom-Json).<user_name>
```
### First login

1. Open `https://<account-id>.signin.aws.amazon.com/console`
2. Sign in with your user name and the temporary password
3. Set a new password

### CLI access without access keys
Requires AWS CLI 2.32.0 or newer.

```bash
aws login --profile d53
aws sts get-caller-identity --profile d53
```
### Connect to a VM with SSM

Install the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html), then:

```bash
aws ssm start-session --target <instance-id> --profile d53
```
