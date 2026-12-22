High-Availability 3-Tier AWS Web Architecture (Terraform + CI/CD)

An automated, multi-AZ 3-tier cloud infrastructure provisioned entirely with Terraform and GitHub Actions, implementing strict network isolation, stateful Security Group chaining, Bastion Host jump-box access, and shift-left Infrastructure as Code (IaC) security scanning with Trivy.

Architecture Overview

![Architecture](screenshots/architecture.jpg)

High-Availability 3-Tier AWS Web Architecture (Terraform + CI/CD)

An automated, multi-AZ 3-tier cloud infrastructure provisioned entirely with Terraform and GitHub Actions, implementing strict network isolation, stateful Security Group chaining, Bastion Host jump-box access, and shift-left Infrastructure as Code (IaC) security scanning with Trivy.

Architecture Overview

![Architecture](screenshots/architecture.jpg)

![Architecture](C:\Users\gowth\aws-3tier-architecture\aws-3tier-terraform\screenshots\architecture.jpg)


Show Code
Download diagram SVG

Layer / Tier	AWS Services	Subnet & AZ Design	Security & Routing Rules
1. Presentation Tier
	Application Load Balancer (ALB) & Bastion Host	2 Public Subnets (10.0.1.0/24, 10.0.2.0/24) in us-east-1a & us-east-1b	Routed via Internet Gateway (0.0.0.0/0). alb-sg allows HTTP (80); bastion-sg allows SSH (22).
2. Application Tier
	2 Ubuntu EC2 Application Servers	2 Private App Subnets (10.0.11.0/24, 10.0.12.0/24) in us-east-1a & us-east-1b	Internal Route Table only (no public IPs). app-sg allows HTTP (80) only from alb-sg and SSH (22) only from bastion-sg.
3. Data Tier
	Amazon RDS MySQL (db.t3.micro)	2 Private DB Subnets (10.0.21.0/24, 10.0.22.0/24) via DB Subnet Group	publicly_accessible = false. db-sg allows MySQL (3306) exclusively from app-sg.


Tech Stack

â€¢ Cloud Platform: AWS (VPC, Subnets, Internet Gateway, Route Tables, Security Groups, ALB, Target Groups, EC2, RDS MySQL)
â€¢ Infrastructure as Code (IaC): Terraform (modularized across vpc.tf, routing.tf, security_groups.tf, compute_and_db.tf, bastion.tf)
â€¢ CI/CD Automation: GitHub Actions
â€¢ DevSecOps Security: Aqua Security Trivy (IaC configuration scanning)

Key Engineering Highlights

â€¢ Zero-Trust Security Group Chaining: Enforced tier-to-tier firewall rules using Security Group ID references (alb-sg -> app-sg -> db-sg) rather than hardcoded IP CIDRs.
â€¢ Multi-AZ Fault Tolerance: Distributed all three tiers across us-east-1a and us-east-1b with active ALB HTTP health checks (/) every 15 seconds.
â€¢ Controlled Administrative Access: Eliminated direct internet exposure on application instances while providing audited jump-box access via a dedicated Bastion Host.
â€¢ Automated IaC Pipeline: Every commit triggers Trivy security checks, terraform validate, and terraform apply using encrypted GitHub Secrets.

## Proof of Work

![Actions](screenshots/actions.png)
![ALB](screenshots/alb.png)
![Target Group](screenshots/target-group.png)
![EC2](screenshots/ec2.png)
![RDS](screenshots/rds.png)
![Browser](screenshots/browser.png)
![Curl](screenshots/curl.png)




Design Trade-Offs & Production Enhancements

â€¢ Outbound Private Subnet Access: Omitted a NAT Gateway in the sandbox environment to comply with IAM cost controls; in production, a NAT Gateway in the public subnet (or AWS VPC Endpoints + SSM Session Manager) enables private OS patching and keyless shell access.
â€¢ Production Scaling & Secrets: Ready to extend with an Auto Scaling Group (ASG), ACM SSL/TLS termination on the ALB, Multi-AZ RDS failover, AWS Secrets Manager for database credentials, and remote Terraform state locking via S3 + DynamoDB.

Show Code
Download diagram SVG

Layer / Tier	AWS Services	Subnet & AZ Design	Security & Routing Rules
1. Presentation Tier
	Application Load Balancer (ALB) & Bastion Host	2 Public Subnets (10.0.1.0/24, 10.0.2.0/24) in us-east-1a & us-east-1b	Routed via Internet Gateway (0.0.0.0/0). alb-sg allows HTTP (80); bastion-sg allows SSH (22).
2. Application Tier
	2 Ubuntu EC2 Application Servers	2 Private App Subnets (10.0.11.0/24, 10.0.12.0/24) in us-east-1a & us-east-1b	Internal Route Table only (no public IPs). app-sg allows HTTP (80) only from alb-sg and SSH (22) only from bastion-sg.
3. Data Tier
	Amazon RDS MySQL (db.t3.micro)	2 Private DB Subnets (10.0.21.0/24, 10.0.22.0/24) via DB Subnet Group	publicly_accessible = false. db-sg allows MySQL (3306) exclusively from app-sg.


Tech Stack

â€¢ Cloud Platform: AWS (VPC, Subnets, Internet Gateway, Route Tables, Security Groups, ALB, Target Groups, EC2, RDS MySQL)
â€¢ Infrastructure as Code (IaC): Terraform (modularized across vpc.tf, routing.tf, security_groups.tf, compute_and_db.tf, bastion.tf)
â€¢ CI/CD Automation: GitHub Actions
â€¢ DevSecOps Security: Aqua Security Trivy (IaC configuration scanning)

Key Engineering Highlights

â€¢ Zero-Trust Security Group Chaining: Enforced tier-to-tier firewall rules using Security Group ID references (alb-sg -> app-sg -> db-sg) rather than hardcoded IP CIDRs.
â€¢ Multi-AZ Fault Tolerance: Distributed all three tiers across us-east-1a and us-east-1b with active ALB HTTP health checks (/) every 15 seconds.
â€¢ Controlled Administrative Access: Eliminated direct internet exposure on application instances while providing audited jump-box access via a dedicated Bastion Host.
â€¢ Automated IaC Pipeline: Every commit triggers Trivy security checks, terraform validate, and terraform apply using encrypted GitHub Secrets.

## Proof of Work

![Actions](screenshots/actions.png)
![ALB](screenshots/alb.png)
![Target Group](screenshots/target-group.png)
![EC2](screenshots/ec2.png)
![RDS](screenshots/rds.png)
![Browser](screenshots/browser.png)
![Curl](screenshots/curl.png)




Design Trade-Offs & Production Enhancements

â€¢ Outbound Private Subnet Access: Omitted a NAT Gateway in the sandbox environment to comply with IAM cost controls; in production, a NAT Gateway in the public subnet (or AWS VPC Endpoints + SSM Session Manager) enables private OS patching and keyless shell access.
â€¢ Production Scaling & Secrets: Ready to extend with an Auto Scaling Group (ASG), ACM SSL/TLS termination on the ALB, Multi-AZ RDS failover, AWS Secrets Manager for database credentials, and remote Terraform state locking via S3 + DynamoDB.
