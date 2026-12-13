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
