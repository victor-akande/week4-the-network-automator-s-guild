output "vpc_id" {
  description = "The ID of the created VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet."
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "The ID of the private subnet."
  value       = aws_subnet.private.id
}

output "nat_gateway_public_ip" {
  description = "The public IP address of the NAT Gateway."
  value       = aws_eip.nat_eip.public_ip
}

output "web_security_group_id" {
  description = "The ID of the web security group."
  value       = aws_security_group.web_sg.id
}

output "private_security_group_id" {
  description = "The ID of the private security group."
  value       = aws_security_group.private_sg.id
}
