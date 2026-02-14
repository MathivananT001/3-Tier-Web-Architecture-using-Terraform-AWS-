output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_az1_id" {
  description = "ID of the public subnet in AZ1"
  value       = aws_subnet.public_az1.id
}

output "public_subnet_az2_id" {
  description = "ID of the public subnet in AZ2"
  value       = aws_subnet.public_az2.id
}

output "private_app_subnet_az1_id" {
  description = "ID of the private app subnet in AZ1"
  value       = aws_subnet.private_app_az1.id
}

output "private_app_subnet_az2_id" {
  description = "ID of the private app subnet in AZ2"
  value       = aws_subnet.private_app_az2.id
}

output "private_db_subnet_az1_id" {
  description = "ID of the private database subnet in AZ1"
  value       = aws_subnet.private_db_az1.id
}

output "private_db_subnet_az2_id" {
  description = "ID of the private database subnet in AZ2"
  value       = aws_subnet.private_db_az2.id
}

output "nat_gateway_az1_public_ip" {
  description = "Public IP of NAT Gateway in AZ1"
  value       = aws_eip.nat_az1.public_ip
}

output "nat_gateway_az2_public_ip" {
  description = "Public IP of NAT Gateway in AZ2"
  value       = aws_eip.nat_az2.public_ip
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}
