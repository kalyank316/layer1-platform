variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "env" {
  description = "Environment name (prod | nft | qa | dev-mrNNN)"
  type        = string
}

variable "layer0_env" {
  description = "Which layer0 to build on — long-lived envs use their own, MR envs use 'dev'"
  type        = string
  default     = "dev"
}

variable "lifetime" {
  description = "Lifetime tag for this layer's resources"
  type        = string
  default     = "permanent"
}
