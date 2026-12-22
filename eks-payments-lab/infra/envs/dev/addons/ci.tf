variable "github_repo" {
  type    = string
  default = "mitasadhukhan340/EKS-Payment-Settlement-Project"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "gha_trust" {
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
      values = ["repo:${var.github_repo}:*",
      "repo:mitasadhukhan340@351820921/EKS-Payment-Settlement-Project@1443891982:*"]
    }
  }
}

resource "aws_iam_role" "gha" {
  name               = "payments-lab-github-actions"
  assume_role_policy = data.aws_iam_policy_document.gha_trust.json
  tags = {
    pipeline-test = "true"
  }
}

resource "aws_iam_role_policy_attachment" "gha_admin" {
  role       = aws_iam_role.gha.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "gha_role_arn" {
  value = aws_iam_role.gha.arn
}