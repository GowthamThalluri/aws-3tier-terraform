# Tier 1: Application Load Balancer Security Group (Public Facing)
resource "aws_security_group" "alb_sg" {
  name        = "three-tier-alb-sg"
  description = "Allow HTTP traffic from the internet"
  vpc_id      = aws_vpc.three_tier_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "alb-sg" }
}

# Tier 2: App Server Security Group (Accepts traffic ONLY from ALB)
resource "aws_security_group" "app_sg" {
  name        = "three-tier-app-sg"
  description = "Allow traffic ONLY from the ALB Security Group"
  vpc_id      = aws_vpc.three_tier_vpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "app-sg" }
}

# Tier 3: Database Security Group (Accepts traffic ONLY from App Servers)
resource "aws_security_group" "db_sg" {
  name        = "three-tier-db-sg"
  description = "Allow MySQL traffic ONLY from App Security Group"
  vpc_id      = aws_vpc.three_tier_vpc.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "db-sg" }
}
