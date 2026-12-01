terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # CLI/CI-driven, local execution. Workspace selected via
  # `terraform workspace select {env}-layer1`
  cloud {
    hostname     = "app.eu.terraform.io"
    organization = "kalyankumar316"
    workspaces {
      tags = ["layer1"]
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ---------------------------------------------------------------------------
# Read layer0 (foundation) outputs.
# For long-lived envs: reads {env}-layer0.
# For ephemeral MR envs: always reads the shared dev-layer0.
# ---------------------------------------------------------------------------
data "terraform_remote_state" "layer0" {
  backend = "remote"
  config = {
    hostname     = "app.eu.terraform.io"
    organization = "kalyankumar316"
    workspaces = {
      name = "${var.layer0_env}-layer0"
    }
  }
}

# ---------------------------------------------------------------------------
# Platform resources — free tier
# An IAM role any layer2 app in this environment can assume,
# plus a platform-config SSM parameter.
# ---------------------------------------------------------------------------
resource "aws_iam_role" "platform" {
  name = "kk-${var.env}-platform-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Layer     = "layer1"
    Env       = var.env
    Lifetime  = var.lifetime
    ManagedBy = "terraform"
  }
}

resource "aws_ssm_parameter" "platform_config" {
  name = "/kk/${var.env}/platform-config"
  type = "String"
  value = jsonencode({
    env           = var.env
    layer0_env    = var.layer0_env
    vpc_id        = data.terraform_remote_state.layer0.outputs.vpc_id
    subnet_id     = data.terraform_remote_state.layer0.outputs.public_subnet_id
    platform_role = aws_iam_role.platform.arn
    lifetime      = var.lifetime
  })

  tags = {
    Layer     = "layer1"
    Env       = var.env
    Lifetime  = var.lifetime
    ManagedBy = "terraform"
  }
}
