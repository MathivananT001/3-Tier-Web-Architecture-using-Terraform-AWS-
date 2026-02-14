# 3-Tier AWS Architecture with Terraform

A production-ready Infrastructure as Code (IaC) solution to deploy a highly available, scalable 3-tier application architecture on AWS using Terraform.

## Architecture Overview

This project deploys:
- **Web Tier**: Public-facing Application Load Balancer with Auto Scaling Group of Amazon Linux 2 instances running Apache
- **Application Tier**: Private application servers with Auto Scaling Group running Python Flask application, accessible via internal Network Load Balancer
- **Database Tier**: Multi-AZ RDS MySQL database with DynamoDB for session storage and application data
- **Monitoring**: CloudWatch dashboards, logs, and alarms for comprehensive observability
- **Security**: Session Manager for EC2 access (no SSH exposed), NACL rules, security groups, and encryption at rest

## Features

✅ **High Availability**: Multi-AZ deployment with auto-scaling
✅ **Security**: 
- IAM roles and policies for least privilege access
- Session Manager instead of SSH for secure EC2 access
- Network ACLs (NACL) for additional network security
- Encryption at rest (KMS) for RDS and DynamoDB
- IMDSv2 enforced on EC2 instances

✅ **Scalability**: Auto Scaling Groups with CPU-based scaling
✅ **Monitoring**: CloudWatch dashboards, logs, and alarms
✅ **DNS**: Route53 integration ready (optional)
✅ **Data Storage**:
  - RDS MySQL for relational data
  - DynamoDB for session storage and application data

## Prerequisites

- AWS Account with appropriate IAM permissions
- Terraform >= 1.0
- AWS CLI configured with credentials
- (Optional) A Route53 hosted zone for DNS

## Project Structure

```
terraform-3tier/
├── modules/
│   ├── network/           # VPC, Subnets, IGW, NAT, NACL
│   ├── iam/              # IAM roles, policies, instance profiles
│   ├── edge/             # ALB, target groups, Route53
│   ├── web/              # Web tier ASG, launch template
│   ├── app/              # App tier ASG, internal NLB
│   ├── db/               # RDS, DynamoDB
│   └── observability/    # CloudWatch logs, dashboards, alarms
├── environments/
│   └── dev/
│       ├── main.tf       # Module composition
│       ├── variables.tf  # Variable definitions
│       ├── outputs.tf    # Output values
│       ├── dev.tfvars    # Dev environment values
│       └── backend.tf    # S3 backend configuration
└── README.md             # This file
```

## Quick Start

### 1. Set Up Backend (First Time Only)

Before deploying, you need an S3 bucket and DynamoDB table for state management:

```bash
cd environments/dev

# Create the backend S3 bucket and DynamoDB table
aws s3api create-bucket \
  --bucket terraform-state-3tier-001 \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1

# Enable versioning on the bucket
aws s3api put-bucket-versioning \
  --bucket terraform-state-3tier-001 \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock-3tier \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region ap-south-1
```

### 2. Deploy Infrastructure

```bash
cd environments/dev

# Initialize Terraform
terraform init

# Review the plan
terraform plan -var-file="dev.tfvars" -var="master_password=YourSecurePassword123"

# Apply the configuration
terraform apply -var-file="dev.tfvars" -var="master_password=YourSecurePassword123"
```

**Note**: The `master_password` is intentionally not in the tfvars file for security. Provide it via CLI argument or use AWS Secrets Manager.

### 3. Access Your Infrastructure

After deployment, you'll get outputs including:

```
alb_dns_name = "web-xxxxx.ap-south-1.elb.amazonaws.com"
rds_hostname = "3tier-app-dev-mysql.xxxxx.ap-south-1.rds.amazonaws.com"
cloudwatch_dashboard_url = "https://console.aws.amazon.com/cloudwatch/..."
```

### 4. Connect to EC2 Instances

Instead of SSH, use AWS Systems Manager Session Manager:

```bash
# List instances
aws ec2 describe-instances \
  --filters "Name=tag:Environment,Values=dev" \
  --query 'Reservations[*].Instances[*].[InstanceId,PrivateIpAddress,Tags[?Key==`Name`].Value|[0]]' \
  --output table

# Connect to an instance
aws ssm start-session --target <instance-id>
```

## Configuration

### Environment Variables

Edit `environments/dev/dev.tfvars` to customize:

- `vpc_cidr`: VPC CIDR block (default: 10.0.0.0/16)
- `web_instance_type`: Web tier instance type (default: t2.micro)
- `app_instance_type`: App tier instance type (default: t2.micro)
- `db_instance_class`: RDS instance class (default: db.t3.micro)
- `web_min_size` / `web_max_size`: Web tier scaling
- `app_min_size` / `app_max_size`: App tier scaling
- `multi_az`: Multi-AZ for RDS (default: false for dev)
- `backup_retention_period`: Database backup retention days

### DNS Configuration (Optional)

To enable Route53 DNS:

1. Update `dev.tfvars`:
```hcl
create_route53_record = true
route53_zone_id      = "Z1234567890ABC"
route53_domain_name  = "app.example.com"
```

2. Re-apply Terraform:
```bash
terraform apply -var-file="dev.tfvars" -var="master_password=YourSecurePassword123"
```

## Monitoring

### CloudWatch Dashboard

Access the dashboard via the output URL or manually:
1. AWS Console → CloudWatch → Dashboards
2. Look for `3tier-app-dev-dashboard`

View metrics for:
- ALB request count, response time, healthy hosts
- EC2 CPU utilization (web and app tiers)
- RDS database metrics
- DynamoDB throughput

### Logs

CloudWatch log groups automatically created:
- `/aws/ec2/3tier-app-dev-web` - Web tier logs
- `/aws/ec2/3tier-app-dev-app` - App tier logs
- `/aws/alb/3tier-app-dev` - ALB access logs

### Alarms

Pre-configured CloudWatch alarms for:
- RDS CPU utilization > 80%
- RDS free storage < 1 GB
- ALB unhealthy hosts
- Application errors in logs
- Auto-scaling thresholds

## Database Access

### From Application (via RDS Proxy optional)

```python
import mysql.connector

conn = mysql.connector.connect(
    host="3tier-app-dev-mysql.xxxxx.ap-south-1.rds.amazonaws.com",
    user="admin",
    password="your_password",
    database="appdb"
)
```

### DynamoDB Access

Sessions are stored in: `3tier-app-dev-sessions` table
Application data in: `3tier-app-dev-app-data` table

Example with AWS SDK:

```python
import boto3

dynamodb = boto3.resource('dynamodb', region_name='ap-south-1')
sessions_table = dynamodb.Table('3tier-app-dev-sessions')

# Store session
sessions_table.put_item(Item={
    'SessionID': 'user-123',
    'UserData': {'username': 'john', 'role': 'admin'},
    'ExpiryTime': int(time.time()) + 3600  # 1 hour TTL
})
```

## Cost Estimation

Using default settings (dev environment):

| Resource | Estimated Cost/Month |
|----------|---------------------|
| ALB | $16 |
| NAT Gateway | $32 |
| EC2 (web) - t2.micro x2 | $8-12 |
| EC2 (app) - t2.micro x2 | $8-12 |
| RDS MySQL - db.t3.micro | $30-40 (single-AZ) |
| DynamoDB | ~$5 |
| **Total** | **~$100-120** |

*Costs will increase with multi-AZ RDS ($60-80) and larger instance types*

## Cleanup

To destroy all resources:

```bash
cd environments/dev

terraform destroy -var-file="dev.tfvars" -var="master_password=YourSecurePassword123"
```

**⚠️ Warning**: This will delete:
- All EC2 instances
- RDS database (unless `deletion_protection` is enabled)
- DynamoDB tables
- VPC and networking resources
- CloudWatch logs and dashboards

## Security Best Practices

✅ **Implemented**:
- Session Manager instead of SSH
- IAM instance roles with minimal permissions
- Network segmentation with subnets and NACLs
- Encryption at rest (RDS, DynamoDB)
- Security groups with least privilege rules
- VPC Flow Logs for traffic monitoring
- CloudWatch alarms for anomalies
- IMDSv2 enforced

🔒 **Additional Recommendations**:
1. Use AWS Secrets Manager for sensitive data
2. Enable MFA for AWS account access
3. Implement WAF rules on ALB for production
4. Use CloudTrail for audit logging
5. Regular backup testing
6. Implement tagging strategy for cost allocation

## Troubleshooting

### instances not registering with ALB target group

Check instance security group allows traffic from ALB:
```bash
aws ec2 describe-security-groups --group-ids <web-sg-id>
```

### RDS connection refused

Ensure:
1. App tier security group has MySQL (3306) inbound rule from RDS SG
2. RDS is in correct subnets
3. RDS endpoint is correct

### Session Manager not working

Ensure:
1. EC2 instances have IAM role with `AmazonSSMManagedInstanceCore` policy
2. Instance has Systems Manager Agent (included in Amazon Linux 2)
3. Instance has outbound internet access (via NAT Gateway)

## Contributing

To extend this architecture:

1. Create a new module in `modules/`
2. Add module composition to `environments/dev/main.tf`
3. Add outputs and variables as needed
4. Test with `terraform plan` before applying

## Support

For issues or improvements, please:
- Check Terraform logs: `TF_LOG=DEBUG terraform apply`
- Review AWS CloudTrail for API errors
- Check EC2 instance user data logs: `/var/log/cloud-init-output.log`

## License

MIT License - Feel free to use and modify for your needs.

## Terraform Commands Reference

```bash
# Initialize backend and modules
terraform init

# Format HCL code
terraform fmt -recursive

# Validate configuration
terraform validate

# Plan changes
terraform plan -var-file="dev.tfvars" -var="master_password=YourPW"

# Apply changes
terraform apply -var-file="dev.tfvars" -var="master_password=YourPW"

# Destroy resources
terraform destroy -var-file="dev.tfvars" -var="master_password=YourPW"

# Show current state
terraform show

# List resources in state
terraform state list

# Show specific resource details
terraform state show module.network.aws_vpc.main
```

---

**Created**: 2026-02-14
**Last Updated**: 2026-02-14
**Terraform Version**: >= 1.0
**AWS Provider Version**: >= 5.0
