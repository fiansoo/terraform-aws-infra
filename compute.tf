resource "aws_key_pair" "ec2_key" {
  key_name   = "${var.name_prefix}-key"
  public_key = file("~/.ssh/ilm-dev-key.pub")
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-key"
    Tier = "compute"
  })
}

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
