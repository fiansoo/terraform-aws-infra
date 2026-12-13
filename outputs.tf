output "vpc_id" {
  description = "ID of the main VPC"
  value       = aws_vpc.main.id
}

output "ec2_public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.ec2_instance.public_ip
}

output "rds_endpoint" {
  description = "Connection endpoint for the RDS PostgreSQL instance"
  value       = aws_db_instance.rds_instace.address
}

output "rds_port" {
  description = "Port on which the RDS PostgreSQL instance listens"
  value       = aws_db_instance.rds_instace.port
}
