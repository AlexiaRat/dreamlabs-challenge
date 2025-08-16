# Dreamlabs DevOps challenge


## Structure

The project follows a modular approach with clear separation of concerns:

```
dreamlabs-challenge/
├── _vpc.tf               # VPC and Internet Gateway resources
├── _subnets.tf           # Subnet definitions and routing tables
├── _nat.tf               # NAT Gateway configuration
├── _security_groups.tf   # Security group rules
├── providers.tf          # AWS provider configuration
├── locals.tf             # Shared variables and tags
└── outputs.tf            # Output definitions
```


### Network architecture

The infrastructure implements a three-tier security model:

```
Internet → Public Subnet → Compute Subnet → Database Subnet
           (10.0.1.0/24)    (10.0.10.0/24)   (10.0.100.0/24)
```

### Security implementation

**Network Isolation**
- Database subnet has no internet routing capability
- Compute subnet accesses internet only through NAT Gateway
- Public subnet is the only tier with direct internet access

**Security Groups (Least Privilege)**
```hcl
# Database only accepts connections from compute tier
ingress {
  from_port       = 5432
  to_port         = 5432
  protocol        = "tcp"
  security_groups = [aws_security_group.compute.id]
}
```

Security group rules use group references rather than CIDR blocks where possible, providing dynamic security updates.

**Key security features:**
- Defense in depth with multiple security layers
- Least privilege access control throughout
- Restricted use of 0.0.0.0/0 CIDR blocks
- Complete database isolation from internet
- Defined egress rules for all security groups


### Deployment

The infrastructure can be deployed with standard Terraform commands:

```bash
# Initialize and deploy
terraform init
terraform plan
terraform apply

# Destroy infrastructure
terraform destroy

# View deployed resources
terraform output
```

### Configuration

All values are parameterized through variables and locals:

```hcl
locals {
  project_name = "dreamlabs-challenge"
  common_tags = {
    Project   = local.project_name
    ManagedBy = "Terraform"
  }
}
```

### Integration

Outputs are provided for integration with other systems:

```hcl
output "compute_subnet_id" {
  description = "ID of the compute subnet"
  value       = aws_subnet.compute.id
}
```

### Architecture

**Public Subnet (10.0.1.0/24)**
- Purpose: Internet-facing resources
- Components: Load balancers, NAT Gateway
- Access: Direct internet connectivity via Internet Gateway

**Compute Subnet (10.0.10.0/24)**
- Purpose: Application tier
- Components: Application servers, containers, microservices
- Access: Outbound internet via NAT Gateway

**Database Subnet (10.0.100.0/24)**
- Purpose: Data persistence layer
- Components: RDS instances, data stores
- Access: No internet connectivity, only accessible from compute tier


### The Reasoning Behind This Design

I went with a three-tier approach because it makes sense to separate things based on their exposure level. The database doesn't need internet access at all, so why give it any? The compute layer needs to download packages and call external APIs, but nobody from outside should directly access it - that's what the NAT Gateway is for.

For cost reasons, I'm using just one NAT Gateway since this is a development setup. These things cost around $45/month each, so in production you'd need three (one per AZ) which gets expensive fast.

## Usage

### Initial deployment

```bash
terraform init      
terraform plan      
terraform apply     
```

### Resource cleanup

```bash
terraform destroy
```

## Implementation

1. **No external modules** - All resources created from base Terraform resources
2. **Single availability zone** - Simplified deployment for development environment
3. **Separate route tables** - Explicit routing control for each subnet tier

## Current Limitations

The current implementation has several limitations:
- Single availability zone deployment
- One NAT Gateway (single point of failure)
- No monitoring infrastructure (VPC Flow Logs, CloudWatch)
- Basic tagging strategy
- Local state management


## Requirements validation

- **Clean structure** - Modular file organization with single responsibility per file
- **Security best practices** - Network isolation, least privilege access, defense in depth
