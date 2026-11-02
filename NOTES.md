# NOTES

## Task 1 - EC2

All 5 instances come from one `instances` map in `task1-ec2/terraform.tfvars`. worker is on io1, db on io2. SSH keys were made locally with ssh-keygen, only the .pub files go to AWS.

Protected instance: **bastion**. It's the only way we SSH into the other boxes, so losing it by accident locks everyone out. The others can just be recreated.

`prevent_destroy` can't be set per key in a for_each, so I split the map on a `protect` flag. The bastion goes into its own resource block, everything else into the other. I also turned on `disable_api_termination` so it can't be killed from the console either.

## Task 2 - Remote state

Backend is in `task1-ec2/backend.tf` (S3, encrypted, bucket assumed to exist).

With local state, two people running apply at the same time each use their own copy of the state. You get duplicate resources, and whoever writes last wins, so the other person's resources are no longer tracked.

With the S3 backend everyone shares one state file, and Terraform takes a lock before apply. The second person gets "Error acquiring the state lock" and has to wait.

I used `use_lockfile` (S3 native locking) instead of DynamoDB since HashiCorp has deprecated the DynamoDB option. Switching back is one line (`dynamodb_table = "..."`).

## Task 3 - IAM

- group1 (engine, ci): no console password, so CLI only. MFA required for engine, not ci, since it's a pipeline.
- group2 (raghav, dev1): console + CLI, MFA required, password reset on first login, read-only on one S3 bucket. Passwords are PGP-encrypted (keybase) so they're not plain text in state.
- roleA: everything except IAM. roleB: can only assume roleC.
- roleC (account B): full access to one bucket, trusts only roleB's ARN.

**IAM users with access keys for engine and ci in prod?**
No. Keys are long-lived and end up leaking (CI vars, laptops, git). For ci I'd use OIDC (e.g. GitHub Actions assumes a role and gets short-lived creds). For engine I'd use an instance profile / task role if it runs in AWS. People should come in through SSO.

**Trusting Account A root vs roleB's ARN?**
Trusting root means anyone in Account A whose own policy allows `sts:AssumeRole` on roleC can get in. roleA would qualify, for example, since it has everything except IAM. Trusting roleB's exact ARN means only roleB, whatever Account A does.

## Task 4 - ci policy

`task4-ci/` creates an ECR repo, a small Fargate service and an artifacts bucket. `ci-policy.json` lets ci push to that one repo, update that one service, and read that one bucket.

Left out on purpose:
- No creating or deleting repos, services or clusters, and no `RunTask`. ci only rolls out new versions; Terraform owns the infra.
- No S3 writes and no other buckets.
- `iam:PassRole` only for the ECS execution role, and only to ECS. Otherwise ci could register a task with an admin role and escalate.

`GetAuthorizationToken` and `RegisterTaskDefinition`/`DescribeTaskDefinition` use `*` because AWS doesn't support scoping them to a resource.

## Task 5 - Bug fix

Fixed version in `task5-fix/main.tf`.

1. **Trust policy:** it said `user/roleB`, but roleB is a role, so it should be `role/roleB`. IAM rejects a principal that doesn't exist, so CreateRole failed with "Invalid principal in policy".
2. **Permissions policy:** `Resource = "*"` gave s3:* on every bucket in the account. I changed it to the bucket ARN plus `bucket/*`. Both are needed: bucket actions like ListBucket match the bucket ARN, and object actions like GetObject match `/*`.
