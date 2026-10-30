resource "aws_ecs_cluster" "main" {
    name = "arrise-ecs-cluster"
}

# ecs pull the image from ecr

resource "aws_iam_role" "task_execution" {
    name = "arrise-ecs-task-execution"

    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
            {
                Action = "sts:AssumeRole"
                Effect = "Allow"
                Principal = {
                    Service = "ecs-tasks.amazonaws.com"
                }
            },
        ]
    })
}

resource "aws_iam_role_policy_attachment" "task_execution" {
    role       = aws_iam_role.task_execution.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"



}
# starts with dummy image, ci can replace it with correct image
resource "aws_ecs_task_definition" "app" {
    family                   = "arrise-app"
    requires_compatibilities = ["FARGATE"]
    network_mode             = "awsvpc"
    cpu                      = "256"
    memory                   = "512"

    execution_role_arn = aws_iam_role.task_execution.arn

    container_definitions = jsonencode([
        {
            name      = "arrise-app"
            image        = "public.ecr.aws/nginx/nginx:latest"
            essential = true
            portMappings = [
                {
                    containerPort = 80
                    hostPort      = 80
                }
            ]
        }
    ])
}

resource "aws_security_group" "app" {
  name   = "arrise-app"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_ecs_service" "app" {
    name            = "arrise-app"
    cluster         = aws_ecs_cluster.main.id
    task_definition = aws_ecs_task_definition.app.arn
    desired_count   = 1
    launch_type     = "FARGATE"

    network_configuration {
        subnets         = data.aws_subnets.default.ids
        assign_public_ip = true
    }
    lifecycle {
        ignore_changes = [task_definition]
    }
}