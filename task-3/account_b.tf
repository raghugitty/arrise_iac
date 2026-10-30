# roleC: full access to one bucket, assumable only by roleB from account A
data "aws_iam_policy_document" "roleC_trust" {
  provider = aws.a

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.roleB.arn]
    }
  }
}

resource "aws_iam_role" "roleC" {
  provider           = aws.b
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}

resource "aws_iam_role_policy" "roleC_s3" {
  provider = aws.b
  name     = "roleC-s3-access"
  role     = aws_iam_role.roleC.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "s3:*"
      Resource = [
        "arn:aws:s3:::${var.bucket_name}",
        "arn:aws:s3:::${var.bucket_name}/*",
      ]
    }]
  })
}
