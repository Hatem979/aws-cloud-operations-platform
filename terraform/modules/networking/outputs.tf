output "vpc_id" {
  description = "Main VPC ID"
  value       = aws_vpc.main_vpc.id
}

output "vpc_cidr" {
  description = "Main VPC CIDR"
  value       = aws_vpc.main_vpc.cidr_block
}

output "availability_zones" {
  description = "Selected Availability Zones"
  value       = var.availability_zones
}

output "public_subnet_ids" {
  description = "Public Subnet IDs"
  value       = aws_subnet.public_subnets[*].id
}

output "private_web_subnet_ids" {
  description = "Private Web Subnet IDs"
  value       = aws_subnet.private_web_subnets[*].id
}

output "private_db_subnet_ids" {
  description = "Private Database Subnet IDs"
  value       = aws_subnet.private_db_subnets[*].id
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.main_igw.id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = aws_nat_gateway.nat_gateways[*].id
}

output "nat_gateway_eips" {
  description = "Elastic IP addresses assigned to NAT Gateways"
  value       = aws_eip.nat_gateway_eips[*].public_ip
}

output "private_web_route_table_ids" {
  description = "Private web route table IDs"
  value       = aws_route_table.private_web_route_tables[*].id
}