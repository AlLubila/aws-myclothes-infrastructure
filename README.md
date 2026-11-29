# MyClothes — AWS Production Infrastructure

Production-ready AWS infrastructure for **MyClothes**, a multi-tier web application. The architecture is designed for high availability, scalability, security, and disaster recovery.

## Explore the repository

- [EC2 bootstrap](scripts/user-data.sh)
- [Instance permissions](policies/iam_policy.json)
- [Deployment screenshots](docs/images)

## Table of Contents

- [Architecture](#architecture)
- [Key Features](#key-features)
- [Deployment Evidence](#deployment-evidence)
- [Repository Structure](#repository-structure)

## Architecture

```mermaid
flowchart TD
    Client([Internet Users]) -->|HTTP :80| ALB[Application Load Balancer<br/>Public Subnets]

    subgraph VPC [VPC: myclothes-prod-vpc — 10.0.0.0/16]
        subgraph PublicSubnets [Public Subnets]
            ALB
        end

        subgraph PrivateAppSubnets [Private Application Subnets]
            EC2_1[EC2 App 01 — AZ1]
            EC2_2[EC2 App 02 — AZ2]
        end

        subgraph PrivateDBSubnets [Private Database Subnets]
            RDS_Primary[(RDS PostgreSQL Primary)]
            RDS_Standby[(RDS PostgreSQL Standby)]
            RDS_Primary <-->|Multi-AZ Sync| RDS_Standby
        end

        Secrets[AWS Secrets Manager]
    end

    ALB -->|Target Group :3000| EC2_1
    ALB -->|Target Group :3000| EC2_2
    EC2_1 -->|IMDSv2 / IAM Role| Secrets
    EC2_2 -->|IMDSv2 / IAM Role| Secrets
    EC2_1 -->|Port 5432| RDS_Primary
    EC2_2 -->|Port 5432| RDS_Primary
```

## Key Features

### High Availability and Auto Scaling

- Multi-AZ VPC deployment
- Public and private subnets
- Application Load Balancer (ALB)
- Auto Scaling Group

### Secrets Management and Security

- No hardcoded credentials
- Dynamic secret retrieval from **AWS Secrets Manager**
- IAM instance profile authentication using IMDSv2

### Least-Privilege Access

- Custom inline IAM policy
- EC2 read access restricted to the production database secret ARN

### Disaster Recovery

- Automated daily backups
- Seven-day backup retention
- Point-in-Time Recovery (PITR)
- RDS deletion protection

## Deployment Evidence

### Network Topology

![VPC resource map](docs/images/vpc-map-1.png.png)

![VPC network topology](docs/images/vpc-map-2.png.png)

### Auto Scaling and Load Balancing

![EC2 launch template](docs/images/launch-template.png)

![Healthy ALB target group](docs/images/alb-target-group.png)

### Security and Credentials

![AWS Secrets Manager configuration](docs/images/secrets-manager.png)

### Database and Disaster Recovery

![RDS PostgreSQL status](docs/images/rds-status.png)

![RDS backup configuration](docs/images/rds-backup.png)

![RDS deletion protection](docs/images/rds-deletion-protection.png)

## Repository Structure

```text
.
├── docs/
│   └── images/              # AWS Console deployment screenshots
├── policies/
│   └── iam_policy.json      # Least-privilege IAM policy
├── scripts/
│   └── user-data.sh         # EC2 bootstrap script
└── README.md
```

The bootstrap script retrieves database credentials from AWS Secrets Manager when an EC2 instance starts. The IAM policy limits access to the required production database secret.
