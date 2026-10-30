resource "aws_iam_group" "group_1" {
  provider = aws.a
  name = "group_1"
  path = "/"
}

resource "aws_iam_group" "group_2" {
  provider = aws.a
  name = "group_2"
  path = "/"
}

resource "aws_iam_user" "group_1" {
  provider = aws.a
  for_each = toset(["engine", "ci"])
  name = each.key
  path = "/"
}

resource "aws_iam_user" "group_2" {
  provider = aws.a
  for_each = toset(["dev", "raghu"])
  name = each.key
  path = "/"
}

resource "aws_iam_group_membership" "group_1_membership" {
  provider = aws.a
  name = "group_1_membership"
  group = aws_iam_group.group_1.name
  users = [for user in aws_iam_user.group_1 : user.name]
}

resource "aws_iam_group_membership" "group_2_membership" {
  provider = aws.a
  name = "group_2_membership"
  group = aws_iam_group.group_2.name
  users = [for user in aws_iam_user.group_2 : user.name]
}

# console passwprd for group2 must be changed

resource "aws_iam_user_login_profile" "group_2" {
  provider = aws.a
  for_each = aws_iam_user.group_2
  user = each.value.name
  password_reset_required = true
  pgp_key = "keybase:${var.keybase_username}"
}

# user can ser their mfa devide and change mfa settings

data "aws_iam_policy_document" "require_mfa" {
  provider = aws.a
  
  statement {
    sid       = "AllowViewAccountInfo"
    actions   = ["iam:GetAccountPasswordPolicy", "iam:ListVirtualMFADevices"]
    resources = ["*"]
  }

  statement {
    sid       = "AllowManageOwnPassword"
    actions   = ["iam:ChangePassword", "iam:GetUser"]
    resources = ["arn:aws:iam::*:user/$${aws:username}"]
  }

  statement {
    sid       = "AllowCreateOwnMFADevice"
    actions   = ["iam:CreateVirtualMFADevice"]
    resources = ["arn:aws:iam::*:mfa/*"]
  }

  statement {
    sid = "AllowManageOwnMFA"
    actions = [
      "iam:DeactivateMFADevice",
      "iam:EnableMFADevice",
      "iam:ListMFADevices",
      "iam:ResyncMFADevice",
    ]
    resources = ["arn:aws:iam::*:user/$${aws:username}"]
  }

  statement {
    sid    = "DenyAllWithoutMFA"
    effect = "Deny"
    not_actions = [
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:GetUser",
      "iam:ChangePassword",
      "iam:GetAccountPasswordPolicy",
      "iam:ListMFADevices",
      "iam:ListVirtualMFADevices",
      "iam:ResyncMFADevice",
      "sts:GetSessionToken",
    ]
    resources = ["*"]

    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
  }
  
}
resource "aws_iam_policy" "require_mfa" {
  provider = aws.a
  name        = "require_mfa"
  description = "Policy to require MFA for all users"
  policy      = data.aws_iam_policy_document.require_mfa.json
}

resource "aws_iam_group_policy_attachment" "group_2_mfa" {
  provider = aws.a
  group      = aws_iam_group.group_2.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

# only engine gets MFA from group1 - ci is a pipeline
resource "aws_iam_user_policy_attachment" "engine_mfa" {
  provider = aws.a
  user       = aws_iam_user.group_1["engine"].name
  policy_arn = aws_iam_policy.require_mfa.arn
}

# list all buckets 
resource "aws_iam_group_policy" "group2_s3_readonly" {
  provider = aws.a
  name     = "s3-readonly"
  group    = aws_iam_group.group2.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListAllMyBuckets", "s3:GetBucketLocation"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::${var.group2_bucket_name}"
      },
      {
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::${var.group2_bucket_name}/*"
      }
    ]
  })
}
resource "aws_iam_group_policy_attachment" "group2_change_password" {
  provider   = aws.a
  group      = aws_iam_group.group2.name
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

data "aws_iam_policy_document" "trust_account_a" {
  provider = aws.a

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_a_id}:root"]
    }
  }
}

# roleA: admin on everything except IAM
resource "aws_iam_role" "roleA" {
  provider           = aws.a
  name               = "roleA"
  assume_role_policy = data.aws_iam_policy_document.trust_account_a.json
}

resource "aws_iam_role_policy" "roleA" {
  provider = aws.a
  name     = "admin-except-iam"
  role     = aws_iam_role.roleA.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      NotAction = "iam:*"
      Resource  = "*"
    }]
  })
}

# roleB: can only assume roleC in account B
resource "aws_iam_role" "roleB" {
  provider           = aws.a
  name               = "roleB"
  assume_role_policy = data.aws_iam_policy_document.trust_account_a.json
}

resource "aws_iam_role_policy" "roleB" {
  provider = aws.a
  name     = "assume-roleC"
  role     = aws_iam_role.roleB.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:aws:iam::${var.account_b_id}:role/roleC"
    }]
  })
}
