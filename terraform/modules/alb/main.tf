resource "aws_lb" "application_load_balancer" {
  name               = "operations-alb"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"

  security_groups = [
    var.alb_security_group_id
  ]

  subnets = var.public_subnet_ids

  enable_deletion_protection = false

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-alb"
    Component = "LoadBalancer"
    Tier      = "Public"
  })
}
resource "aws_lb_target_group" "application_target_group" {
  name        = "operations-tg"
  port        = 8080
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = "traffic-port"
    path                = "/health"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-tg"
    Component = "LoadBalancer"
    Tier      = "Private"
  })
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.application_load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.application_target_group.arn
  }

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-http-listener"
    Component = "LoadBalancer"
  })
}

