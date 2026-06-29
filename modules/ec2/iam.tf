resource "aws_iam_role" "bastion" {
  name = "${var.name_tag}-bastion-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.name_tag}-bastion-role"
  }
}

resource "aws_iam_policy" "bastion_eks_readonly" {
  name        = "${var.name_tag}-bastion-eks-readonly"
  description = "Allow bastion EC2 to query EKS clusters and node groups"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster",
          "eks:ListClusters",
          "eks:ListNodegroups",
          "eks:DescribeNodegroup",
          "eks:DescribeFargateProfile"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "bastion_eks_readonly" {
  role       = aws_iam_role.bastion.name
  policy_arn = aws_iam_policy.bastion_eks_readonly.arn
}

resource "aws_iam_instance_profile" "bastion" {
  name = "${var.name_tag}-bastion-profile"
  role = aws_iam_role.bastion.name
}
