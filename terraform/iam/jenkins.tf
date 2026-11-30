
data "aws_caller_identity" "current" {}

# Dedicated IAM identity for the local Jenkins server
resource "aws_iam_user" "jenkins" {
  name = "cloudnative-jenkins-user"

  tags = {
    Name    = "cloudnative-jenkins-user"
    Project = "cloudnative-aws-devops-platform"
  }
}

# Allow Jenkins to push images to the product-api ECR repository
# and retrieve EKS cluster connection details.
resource "aws_iam_policy" "jenkins_deployer" {
  name        = "cloudnative-jenkins-deployer-policy"
  description = "Restricted ECR push and EKS describe permissions for Jenkins"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ECRAuthentication"
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },
      {
        Sid    = "PushProductApiImage"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart"
        ]

        Resource = "arn:aws:ecr:ap-south-1:${data.aws_caller_identity.current.account_id}:repository/product-api"
      },
      {
        Sid    = "DescribeEKSCluster"
        Effect = "Allow"

        Action = [
          "eks:DescribeCluster"
        ]

        Resource = "arn:aws:eks:ap-south-1:${data.aws_caller_identity.current.account_id}:cluster/cloudnative-eks"
      }
    ]
  })
}

# Attach the restricted policy to the Jenkins IAM user
resource "aws_iam_user_policy_attachment" "jenkins_deployer" {
  user       = aws_iam_user.jenkins.name
  policy_arn = aws_iam_policy.jenkins_deployer.arn
}

# Output Jenkins IAM user ARN
output "jenkins_user_arn" {
  value = aws_iam_user.jenkins.arn
}
