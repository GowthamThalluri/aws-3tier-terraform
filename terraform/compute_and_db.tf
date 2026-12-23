data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "three-tier-db-subnet-group"
  subnet_ids = [aws_subnet.private_db_1.id, aws_subnet.private_db_2.id]
  tags       = { Name = "three-tier-db-subnet-group" }
}

resource "aws_db_instance" "app_db" {
  identifier             = "three-tier-mysql-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "appdb"
  username               = "admin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false
}

resource "aws_instance" "app_server_1" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_app_1.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  user_data = <<-EOF
              #!/bin/bash
              mkdir -p /var/www/html
              PRIVATE_IP=$(hostname -I | awk '{print $1}')
              DB_HOST="${aws_db_instance.app_db.address}"
              DB_STATUS=$(python3 -c "import socket; s=socket.socket(); s.settimeout(3); print('REACHABLE (Port 3306 Open)' if s.connect_ex(('$DB_HOST', 3306))==0 else 'UNREACHABLE')")
              cat <<HTML > /var/www/html/index.html
              <h1>3-Tier AWS Architecture - App Server 1 (AZ: us-east-1a)</h1>
              <p><b>Private IP:</b> $PRIVATE_IP</p>
              <p><b>Database Host:</b> $DB_HOST:3306</p>
              <p><b>DB Network Check:</b> $DB_STATUS</p>
              HTML
              cd /var/www/html && nohup python3 -m http.server 80 &
              EOF

  tags = { Name = "private-app-server-1" }
}

resource "aws_instance" "app_server_2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_app_2.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  user_data = <<-EOF
              #!/bin/bash
              mkdir -p /var/www/html
              PRIVATE_IP=$(hostname -I | awk '{print $1}')
              DB_HOST="${aws_db_instance.app_db.address}"
              DB_STATUS=$(python3 -c "import socket; s=socket.socket(); s.settimeout(3); print('REACHABLE (Port 3306 Open)' if s.connect_ex(('$DB_HOST', 3306))==0 else 'UNREACHABLE')")
              cat <<HTML > /var/www/html/index.html
              <h1>3-Tier AWS Architecture - App Server 2 (AZ: us-east-1b)</h1>
              <p><b>Private IP:</b> $PRIVATE_IP</p>
              <p><b>Database Host:</b> $DB_HOST:3306</p>
              <p><b>DB Network Check:</b> $DB_STATUS</p>
              HTML
              cd /var/www/html && nohup python3 -m http.server 80 &
              EOF

  tags = { Name = "private-app-server-2" }
}

resource "aws_lb" "web_alb" {
  name               = "three-tier-web-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  tags               = { Name = "three-tier-alb" }
}

resource "aws_lb_target_group" "app_tg" {
  name     = "three-tier-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.three_tier_vpc.id

  health_check {
    path                = "/"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "app_1" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app_server_1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "app_2" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app_server_2.id
  port             = 80
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.web_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}

output "alb_dns_name" {
  description = "Open this URL in your browser to test the 3-Tier App"
  value       = "http://${aws_lb.web_alb.dns_name}"
}
