resource "aws_launch_template" "foobar" {
  name_prefix   = "foobar"
  image_id      = "ami-068c0051b15cdb816"
  instance_type = "t3.micro"
  key_name      = "kar_aws"
  vpc_security_group_ids = [aws_security_group.allow_tls.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
  EOF
  )  
}

resource "aws_autoscaling_group" "bar" {
  desired_capacity = 1
  max_size         = 3
  min_size         = 1

  vpc_zone_identifier = [
    aws_subnet.public.id,
    aws_subnet.public2.id
  ]

  target_group_arns = [aws_lb_target_group.web_tg.arn]

  launch_template {
    id      = aws_launch_template.foobar.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300
}
