# ALB Security Group

resource "aws_security_group" "alb_security_group" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-alb-sg"
    Component = "ALB"
    Tier      = "Public"
  })
}

# Allow HTTP from Internet

resource "aws_vpc_security_group_ingress_rule" "alb_http_ingress" {
  security_group_id = aws_security_group.alb_security_group.id

  description = "Allow HTTP traffic from the Internet"

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-alb-http-ingress"
  })
}

# Allow ALB to communicate with Application EC2

resource "aws_vpc_security_group_egress_rule" "alb_to_app_egress" {
  security_group_id = aws_security_group.alb_security_group.id

  description = "Allow ALB to reach Application EC2 on port 8080"

  referenced_security_group_id = aws_security_group.app_security_group.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-alb-to-app-egress"
  })
}

# Application Security Group

resource "aws_security_group" "app_security_group" {
  name        = "${var.project_name}-${var.environment}-app-sg"
  description = "Security group for Application EC2 instances"
  vpc_id      = var.vpc_id


  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-app-sg"
    Component = "Application"
    Tier      = "Private"
  })
}

# Allow traffic only from ALB Security Group

resource "aws_vpc_security_group_ingress_rule" "app_from_alb_ingress" {
  security_group_id = aws_security_group.app_security_group.id

  description = "Allow application traffic only from ALB"

  referenced_security_group_id = aws_security_group.alb_security_group.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-from-alb-ingress"
  })
}

# Allow Application to connect to Database

resource "aws_vpc_security_group_egress_rule" "app_to_db_egress" {
  security_group_id = aws_security_group.app_security_group.id

  description = "Allow application to connect to database on port 3306"

  referenced_security_group_id = aws_security_group.db_security_group.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-to-db-egress"
  })
}

# Allow HTTPS outbound for AWS Systems Manager

resource "aws_vpc_security_group_egress_rule" "app_ssm_https_egress" {
  security_group_id = aws_security_group.app_security_group.id

  description = "Allow outbound HTTPS for AWS Systems Manager"

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-ssm-https-egress"
  })
}

# Database Security Group

resource "aws_security_group" "db_security_group" {
  name        = "${var.project_name}-${var.environment}-db-sg"
  description = "Security group for Database instances"
  vpc_id      = var.vpc_id

  egress = []

  tags = merge(var.common_tags, {
    Name      = "${var.project_name}-${var.environment}-db-sg"
    Component = "Database"
    Tier      = "Private"
  })
}

# Allow MySQL traffic only from Application Security Group

resource "aws_vpc_security_group_ingress_rule" "db_from_app_ingress" {
  security_group_id = aws_security_group.db_security_group.id

  description = "Allow MySQL traffic only from Application"

  referenced_security_group_id = aws_security_group.app_security_group.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-db-from-app-ingress"
  })
}
