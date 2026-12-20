data "aws_iam_policy_document" "github_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_repo}:pull_request",
        "repo:${var.github_repo}:ref:refs/heads/main",
      ]
    }
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

resource "aws_iam_role" "gha_terraform_plan" {
  name               = "${var.project}-gha-terraform-plan"
  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json
  tags               = { Project = var.project }
}

data "aws_iam_policy_document" "gha_terraform_plan" {
  #checkov:skip=CKV_AWS_356:Describe* actions require wildcard resource
  statement {
    actions   = ["ec2:Describe*", "iam:Get*", "s3:List*"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "gha_terraform_plan" {
  name   = "${var.project}-gha-terraform-plan"
  role   = aws_iam_role.gha_terraform_plan.id
  policy = data.aws_iam_policy_document.gha_terraform_plan.json
}
