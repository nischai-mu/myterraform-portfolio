resource "aws_instance" "web" {
  ami           = "ami-068c0051b15cdb816"  # Amazon Linux 2 AMI
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public.id
  key_name      = "kar_aws"
  vpc_security_group_ids = [aws_security_group.allow_tls.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
  EOF

  tags = {
    Name = "web-server"
  }
}

