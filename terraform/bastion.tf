# 1. Bastion Security Group (Allows SSH on Port 22)
resource "aws_security_group" "bastion_sg" {
  name        = "three-tier-bastion-sg"
  description = "Allow SSH access to Bastion Host"
  vpc_id      = aws_vpc.three_tier_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # In production, restrict to your office/VPN IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "bastion-sg" }
}

# 2. Allow Private App Servers to accept SSH ONLY from the Bastion Host
resource "aws_security_group_rule" "allow_ssh_from_bastion" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  security_group_id        = aws_security_group.app_sg.id
  source_security_group_id = aws_security_group.bastion_sg.id
}

# 3. Bastion EC2 Instance (Placed in Public Subnet 1)
resource "aws_instance" "bastion_host" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  tags = { Name = "three-tier-bastion-host" }
}

output "bastion_public_ip" {
  description = "Public IP of the Bastion Host (Jump Box)"
  value       = aws_instance.bastion_host.public_ip
}
