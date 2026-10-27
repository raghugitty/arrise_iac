output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = merge(
    { for k, v in aws_instance.ec2_instance : k => v.id },
    { for k, v in aws_instance.protected_ec2_instance : k => v.id }
  )
}

output "private_ips" {
    value = merge(
        { for k, v in aws_instance.ec2_instance : k => v.private_ip },
        { for k, v in aws_instance.protected_ec2_instance : k => v.private_ip }
    )
}