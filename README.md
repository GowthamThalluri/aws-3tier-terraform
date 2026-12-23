3-Tier AWS Web Architecture (Terraform + CI/CD)

An automated 3-tier cloud infrastructure provisioned with Terraform and GitHub Actions and tested in a KodeKloud AWS sandbox. Implements strict network isolation across Public and Private Subnets, stateful Security Group chaining, IP-restricted Bastion Host jump-box access, live database port reachability verification, and shift-left IaC security scanning with Trivy.

Architecture Overview


Layer / Tier	AWS Services	Subnet & AZ Design	Security & Routing Rules
1. Presentation Tier
	Application Load Balancer (ALB) & Bastion Host	2 Public Subnets (10.0.1.0/24, 10.0.2.0/24) in us-east-1a & us-east-1b	Routed via Internet Gateway (0.0.0.0/0). alb-sg allows HTTP (80); bastion-sg restricts SSH (22) strictly to MY_IP_CIDR.
2. Application Tier
	2 Ubuntu EC2 Application Servers	2 Private App Subnets (10.0.11.0/24, 10.0.12.0/24) in us-east-1a & us-east-1b	Internal Route Table only (no public IPs). app-sg allows HTTP (80) only from alb-sg and SSH (22) only from bastion-sg.
3. Data Tier
	Amazon RDS MySQL 8.0 (db.t3.micro, Single-AZ)	2 Private DB Subnets (10.0.21.0/24, 10.0.22.0/24) via DB Subnet Group	publicly_accessible = false. db-sg allows MySQL (3306) exclusively from app-sg.


Tech Stack

• Cloud Platform: AWS (VPC, Subnets, Internet Gateway, Route Tables, Security Groups, ALB, Target Groups, EC2, RDS MySQL, S3 Terraform State)
• Infrastructure as Code (IaC): Terraform (vpc.tf, routing.tf, security_groups.tf, compute_and_db.tf, bastion.tf, backend.tf)
• CI/CD & Security: GitHub Actions (automatic validate on push; manual workflow_dispatch deployment) & pinned Aqua Security Trivy (v0.35.0)

Key Engineering Highlights

• Zero-Trust Security Group Chaining: Enforced tier-to-tier firewall rules using inline Security Group ID references (alb-sg -> app-sg -> db-sg) and injected database credentials securely via GitHub Secrets (var.db_password).
• Multi-AZ Compute & Failover Verification: Distributed application servers across us-east-1a and us-east-1b behind an ALB with 15-second HTTP health checks; verified seamless failover when stopping App Server 1.
• Verified Private Network Connectivity: Validated end-to-end TCP reachability from private app servers to RDS port 3306 and tested SSH agent-forwarded jump access through the Bastion Host.
• Remote State Management: Configured an S3 backend (tfstate-3tier-<account>-us-east-1) so Terraform tracks state across manual workflow runs within the active sandbox session.

Proof of Work


1. Automated CI/CD Pipeline (GitHub Actions + Terraform + S3 State)


2. Multi-AZ EC2 Compute, ALB & Target Group Health (2/2 Healthy)




3. Private Amazon RDS MySQL Database (Publicly Accessible: No)


4. Live Multi-AZ Traffic Distribution & Private Network Verification



Design Trade-Offs & Sandbox Scope

• Sandbox Execution: Built and verified inside a 3-hour KodeKloud AWS sandbox; deployment is triggered manually via workflow_dispatch because temporary sandbox credentials expire between sessions.
• No NAT Gateway: Omitted a NAT Gateway to stay within sandbox IAM/cost limits (private servers have no outbound internet access); in production, a NAT Gateway or AWS VPC Endpoints + SSM Session Manager would be added alongside Multi-AZ RDS failover and ACM TLS termination.
