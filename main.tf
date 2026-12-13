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

# Security Group for VPC EC2 instance
resource "aws_security_group" "ec2_sg" {
  name        = "vpc-sg-ec2"
  description = "Security group for VPC instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "https from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-sg"
    Tier = "compute"
  })
}

# Security group for rds
resource "aws_security_group" "rds_sg" {
  name        = "rds_sg"
  description = "Security group for Rds instance"
  vpc_id      = aws_vpc.main.id
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-sg"
    Tier = "database"
  })

}
resource "aws_key_pair" "ec2_key" {
  key_name   = "${var.name_prefix}-key"
  public_key = file("~/.ssh/ilm-dev-key.pub")
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-key"
    Tier = "compute"
  })
}
# EC2 Instance in  VPC
resource "aws_instance" "ec2_instance" {
  ami                    = data.aws_ami.primary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.ec2.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  key_name               = aws_key_pair.ec2_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_ecr_pull.name
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-instance"
    Tier = "compute"
  })
}
# Rds in vpc
resource "aws_db_instance" "rds_instace" {
  allocated_storage       = 10
  db_name                 = "incident_lifecycle_manager"
  engine                  = "postgres"
  engine_version          = "18"
  instance_class          = "db.t3.micro"
  username                = var.db_username
  password                = var.db_password
  parameter_group_name    = "default.postgres18"
  skip_final_snapshot     = true
  db_subnet_group_name    = aws_db_subnet_group.postgres.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  publicly_accessible     = false
  storage_encrypted       = true
  deletion_protection     = false
  backup_retention_period = 7
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rds-postgres"
    Tier = "database"
  })
}

resource "aws_ecr_repository" "ecr" {
  for_each = local.ecr_repositories

  name                 = each.key
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(local.common_tags, {
    Name = each.key
    Tier = "registry"
  })
}


data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "ec2_ecr_pull" {
  statement {
    sid       = "AllowEcrAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowEcrPullIncidentRepos"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [
      for repo in local.ecr_repositories :
      "arn:aws:ecr:eu-north-1:381904000835:repository/${repo}"
    ]
  }
}

resource "aws_iam_role" "ec2_ecr_pull" {
  name               = "${var.name_prefix}-ec2-ecr-pull-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-ecr-pull-role"
    Tier = "compute"
  })
}

resource "aws_iam_policy" "ec2_ecr_pull" {
  name   = "${var.name_prefix}-ec2-ecr-pull-policy"
  policy = data.aws_iam_policy_document.ec2_ecr_pull.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-ecr-pull-policy"
    Tier = "compute"
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ecr_pull" {
  role       = aws_iam_role.ec2_ecr_pull.name
  policy_arn = aws_iam_policy.ec2_ecr_pull.arn
}

resource "aws_iam_instance_profile" "ec2_ecr_pull" {
  name = "${var.name_prefix}-ec2-ecr-pull-profile"
  role = aws_iam_role.ec2_ecr_pull.name

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-ecr-pull-profile"
    Tier = "compute"
  })
}
