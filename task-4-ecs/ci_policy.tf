resource "aws_iam_policy" "ci" {
  name = "ci-pipeline"
  description = "Policy for CI pipeline to push to ecr, deploy to ecs and read from s3"
  policy = templatefile("${path.module}/ci_policy.json.tpl", {
    ecr_repo_arn
    ecs_service_arn
    execution_role_arn
    bucket_arn
  })
}

resource "aws_iam_user_policy_attachment" "ci" {
  user       = var.ci_user_name
  policy_arn = aws_iam_policy.ci.arn
}