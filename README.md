# Incident Lifecycle Manager · AWS infrastructure

Terraform provisions the AWS environment for [Incident Lifecycle Manager](https://github.com/fiansoo/incident-lifecycle-manager), a self-hosted application that helps on-call teams track incidents from alert to resolution.

The design keeps the application on **one EC2 host**, puts PostgreSQL in private subnets and gives the host read access to **nine ECR repositories**. The [deployment scripts](https://github.com/fiansoo/incident-lifecycle-manager-deploy) handle releases and recovery.

## Architecture

```mermaid
flowchart LR
    User[Client] -->|HTTPS · 443| Host
    subgraph VPC[AWS VPC]
        subgraph Public[Public subnet]
            Host[EC2 · Ubuntu 24.04]
        end
        subgraph Private[Private DB subnet group · two AZs]
            DB[(RDS PostgreSQL)]
        end
        Host -->|TCP · 5432| DB
    end
    Host -->|Pull via instance role| Registry[ECR · 9 repositories]
```

The arrows show the intended application traffic once services are running. Terraform creates the resources and access rules. A successful apply alone does not start the application.

| Decision | What it changes |
| --- | --- |
| [Private database](database.tf) | RDS has no public endpoint exposure. Its [security group](network.tf) accepts PostgreSQL connections only from the EC2 security group. |
| [Instance role](iam.tf) | EC2 can request an ECR authorization token and pull project images without storing long-lived AWS keys on the host. |
| [Immutable image tags](ecr.tf) | A published tag cannot be overwritten. Each release needs a new tag. ECR scans images on push. |
| [Remote state](backend.tf) | Terraform uses encrypted S3 state and a lock file to coordinate writes. The bucket must already exist. |

**Availability trade-off:** the two private subnets give RDS a choice of Availability Zones. They do not enable Multi-AZ failover. The single EC2 host is also a single point of failure.

## Inspect the configuration

Use Terraform 1.10 or later for S3 lock files. The [provider configuration](providers.tf) selects AWS provider 6.x. Run these commands from a fresh checkout.

```sh
git clone https://github.com/fiansoo/terraform-aws-infra.git
cd terraform-aws-infra
terraform fmt -check
terraform init -backend=false
terraform validate
```

The provider download needs network access. These checks do not provision resources or test whether AWS accepts the selected database configuration.

## Plan in your own AWS account

Before connecting Terraform to AWS, review these project-specific settings.

1. **State.** Update the bucket, region and state key in [backend.tf](backend.tf) for your own environment. Use a private, versioned bucket with permissions for state and lock files.
2. **Identity.** Configure your AWS credentials. The repository ARNs in [iam.tf](iam.tf) contain a fixed account and region. Adapt them to your account and region before planning.
3. **Access.** Set the public key path in [compute.tf](compute.tf) to an existing public key. The current path is `~/.ssh/ilm-dev-key.pub`. In [network.tf](network.tf), restrict SSH to a trusted source before deployment. The checked-in rule allows IPv4 traffic from anywhere on port 22.
4. **Resources.** Review [variables.tf](variables.tf) and [locals.tf](locals.tf). Defaults include `eu-north-1`, a `t3.micro` host and fixed repository names. Check the PostgreSQL version, instance class and storage size against availability in your region.

```sh
terraform init -reconfigure
terraform plan
```

Terraform prompts for `db_username` and `db_password` if unset. You can also inject `TF_VAR_db_username` and `TF_VAR_db_password` through a secret manager. Sensitive variables can still appear in state. Keep state, saved plans and credentials private.

Review the plan before running `terraform apply`. AWS resources can incur charges. After provisioning, `terraform output` reports the VPC ID, EC2 public IP, RDS endpoint and port.

> **Before teardown:** RDS storage is encrypted and automated backups are retained for seven days during operation. Deletion protection is off and the final snapshot is skipped. Create and verify a separate snapshot before destroying any database you need to keep.
