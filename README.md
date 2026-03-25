# deploy-infra

Infrastructure-as-code for the Payments API platform.

## Structure

```
terraform/     — AWS infrastructure (VPC, RDS, ECS, IAM, S3)
helm/          — Helm chart for payments-api
.github/       — CI/CD workflows and CODEOWNERS
scripts/       — Deployment helper scripts
```

## Quick start

```bash
make plan          # Terraform plan for staging
make apply         # Apply to staging
make deploy-helm   # Deploy Helm chart to ECS/EKS
```

## Environments

| Environment | Account    | Region     |
|-------------|------------|------------|
| staging     | 111111111  | us-east-1  |
| production  | 222222222  | us-east-1  |

## Prerequisites

- Terraform >= 1.5
- Helm >= 3.12
- AWS CLI v2 configured with SSO
- kubectl with EKS context
