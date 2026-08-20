resource "aws_lb" "webserver_alb" {
  name                       = "webserver-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.allow_http_alb.id]
  subnets                    = [for subnet in aws_subnet.public_subnets : subnet.id]
  enable_deletion_protection = false # PoC option!!
  tags = {
    Environment = "production"
  }
}

# Connect ASG up to the Application Load Balancer
resource "aws_alb_target_group" "webtg" {
  name     = "webtg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.vpc_braca.id
}

# Define a listener
resource "aws_alb_listener" "webserver_alb_listener" {
  load_balancer_arn = aws_lb.webserver_alb.arn
  port              = "80"
  protocol          = "HTTP"
  default_action {
    target_group_arn = aws_alb_target_group.webtg.arn
    type             = "forward"
  }
}