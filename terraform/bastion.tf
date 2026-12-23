resource "aws_key_pair" "deployer" {
  key_name   = "three-tier-key"
  public_key = file("${path.module}/threetier.pub")
}

resource "aws_instance" "bastion_host" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  tags = { Name = "three-tier-bastion-host" }
}

output "bastion_public_ip" {
  description = "Public IP of the Bastion Host (Jump Box)"
  value       = aws_instance.bastion_host.public_ip
}
