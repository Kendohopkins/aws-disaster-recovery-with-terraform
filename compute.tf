resource "aws_launch_template" "webserver_lt" {
  name_prefix   = "webserver"
  image_id      = var.image_id
  instance_type = "t3.micro"
  #subnet_id     = aws_subnet.webserver_subnet.id
  vpc_security_group_ids = ["${aws_security_group.allow_http.id}"]
  #vpc_security_group_ids = ["${aws_security_group.allow_http.id}","${aws_security_group.allow_ssh.id}"]

  user_data = base64encode(templatefile("user_data.tftpl", {}))
}

resource "aws_autoscaling_group" "webserver_autoscaler" {
  desired_capacity    = 0
  max_size            = 2
  min_size            = 0
  vpc_zone_identifier = aws_subnet.public_subnets[*].id
  launch_template {
    id      = aws_launch_template.webserver_lt.id
    version = aws_launch_template.webserver_lt.latest_version
  }
  target_group_arns = [
    "${aws_alb_target_group.webtg.arn}"
  ]
}