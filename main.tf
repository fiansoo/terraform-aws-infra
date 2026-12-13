resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-vpc"
    Tier = "network"
  })
}

resource "aws_subnet" "ec2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.ec2_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-subnet-a"
    Tier = "compute"
  })
}

resource "aws_subnet" "rds_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.rds_subnet_a_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-private-a"
    Tier = "database"
  })
}

resource "aws_subnet" "rds_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.rds_subnet_b_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-private-b"
    Tier = "database"
  })
}

resource "aws_db_subnet_group" "postgres" {
  name        = "${var.name_prefix}-rds-subnet-group"
  description = "Private subnets across two Availability Zones for RDS PostgreSQL"
  subnet_ids  = [aws_subnet.rds_a.id, aws_subnet.rds_b.id]

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-subnet-group"
    Tier = "database"
  })
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-gw"
  })
}
resource "aws_route_table" "ec2_route" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-route-table"
  })

}

resource "aws_route_table_association" "ec2_rta" {
  subnet_id      = aws_subnet.ec2.id
  route_table_id = aws_route_table.ec2_route.id
}

#
#
#
# # Security Group for Primary VPC EC2 instance
# resource "aws_security_group" "primary_sg" {
#   provider    = aws.primary
#   name        = "primary-vpc-sg"
#   description = "Security group for Primary VPC instance"
#   vpc_id      = aws_vpc.main.id
#
#   ingress {
#     description = "SSH from anywhere"
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#
#   ingress {
#     description = "ICMP from Secondary VPC"
#     from_port   = -1
#     to_port     = -1
#     protocol    = "icmp"
#     cidr_blocks = [var.secondary_vpc_cidr]
#   }
#
#   ingress {
#     description = "All traffic from Secondary VPC"
#     from_port   = 0
#     to_port     = 65535
#     protocol    = "tcp"
#     cidr_blocks = [var.secondary_vpc_cidr]
#   }
#
#   egress {
#     description = "Allow all outbound traffic"
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#
#   tags = {
#     Name        = "Primary-VPC-SG"
#     Environment = "Demo"
#   }
# }
#
# # EC2 Instance in Primary VPC
# resource "aws_instance" "primary_instance" {
#   provider               = aws.primary
#   ami                    = data.aws_ami.primary_ami.id
#   instance_type          = var.instance_type
#   subnet_id              = aws_subnet.primary_subnet.id
#   vpc_security_group_ids = [aws_security_group.primary_sg.id]
#   key_name               = var.primary_key_name
#
#   user_data = local.primary_user_data
#
#   tags = {
#     Name        = "Primary-VPC-Instance"
#     Environment = "Demo"
#     Region      = var.primary
#   }
#
# }
