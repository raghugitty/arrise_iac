data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

resource "aws_key_pair" "key_pair" {
  for_each   = var.instance
  key_name   = "${var.environment}-${each.key}-key"
  public_key = file(each.value.public_key_path)
}

locals {
   protected = {for k, v in var.instance : k => v if v.protect}
   others  = {for k, v in var.instance : k => v if !v.protect}

}

resource "aws_instance" "ec2_instance" {
    for_each = locals.others
    ami        = data.aws_ami.amazon_linux.id
    instance_type = each.value.instance_type
    key_name = aws_key_pair.key_pair[each.key].key_name

    root_block_device {
        volume_size = each.value.volume_size
        volume_type = each.value.volume_type
        iops        = lookup(each.value, "iops", null)
    }

    tags = {
        Name        = "${var.environment}-${each.key}"
        Environment = var.environment
        Owner       = var.owner
    }
}

resource "aws_instance" "protected_ec2_instance" {
    for_each = locals.protected
    ami        = data.aws_ami.amazon_linux.id
    instance_type = each.value.instance_type
    key_name = aws_key_pair.key_pair[each.key].key_name
    disable_api_termination = true
    root_block_device {
        volume_size = each.value.volume_size
        volume_type = each.value.volume_type
        iops        = lookup(each.value, "iops", null)
    }

    tags = {
        Name        = "${var.environment}-${each.key}"
        Environment = var.environment
        Owner       = var.owner
    }
    lifecycle {
        prevent_destroy = true
    }
}