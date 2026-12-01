output "platform_role_arn" {
  description = "IAM role ARN — consumed by layer2 via remote state"
  value       = aws_iam_role.platform.arn
}

output "platform_config_ssm" {
  description = "SSM parameter holding platform config"
  value       = aws_ssm_parameter.platform_config.name
}

output "layer0_vpc_id" {
  description = "VPC ID passed through from layer0"
  value       = data.terraform_remote_state.layer0.outputs.vpc_id
}
