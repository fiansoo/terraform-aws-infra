# Terraform AWS Labs: VPC Peering & Built-in Functions

Hands-on Terraform labs in `eu-north-1` (and multi-region VPC peering) covering IAM policy sizing and read permissions, VPC networking, peering routing, security groups, and built-in Terraform functions for JSON configuration, normalization, validation, and AWS resources.

## What I Built & Learned

- **VPC Networking, Peering & Routing:** Provisioned `aws_vpc`, `aws_subnet`, `aws_route_table`, `aws_route_table_association`, `aws_vpc_peering_connection`, `aws_vpc_peering_connection_accepter`, and bidirectional `aws_route` entries (`primary_to_secondary`, `secondary_to_primary`) across regions/CIDRs, while separating public-internet gateway routing from private cross-VPC peering routes.
- **Security Groups & EC2 Instances:** Configured `aws_security_group` rules (SSH, ICMP with `-1` ports, and TCP ranges) and launched `aws_instance` workloads using `eu-north-1`-supported instance types (`t3.micro`) and `user_data` scripts.
- **IAM Policy Guardrails & State Operations:** Moved oversized inline policies (hitting the 2,048 non-whitespace character limit) into a customer-managed IAM policy (`terraform-vpc-peering-lab`) and added read actions (`ec2:DescribeVpcAttribute`, `ec2:DescribeInstanceTypes`, `ec2:DescribeVolumes`, `ec2:DescribeInstanceCreditSpecifications`, `ec2:DescribeNetworkInterfaces`) required during `terraform apply` and `terraform destroy`.
- **Safe JSON Loading & Merging:** Checked file presence and content with `fileexists`, `file`, `trimspace`, `length`, `jsondecode`, and `merge` against `default_config` so missing files or keys fall back cleanly.
- **String, Collection & Numeric Transforms:** Normalized project/environment names and S3 prefixes with `lower`, `replace`, `trim`, `substr`, `split`, `join`, `toset`, and `for` expressions, and summarized credit adjustments with `sum`, `max` (guarded for empty lists), and `abs`.
- **Validation & AWS Resources:** Checked suffix/pattern rules (`endswith`, `can`, `regex`, `lifecycle` `precondition`), formatted timestamps (`formatdate`, `timestamp`), tagged resources via `merge`, and wired `aws_s3_bucket` plus `aws_secretsmanager_secret` / `aws_secretsmanager_secret_version` (`jsonencode`) in `main.tf`.

## Workflow

```bash
terraform validate
terraform plan
terraform apply -auto-approve
terraform output
terraform destroy -auto-approve
```
