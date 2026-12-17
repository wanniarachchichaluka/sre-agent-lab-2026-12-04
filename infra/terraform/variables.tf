variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "project" {
  type    = string
  default = "sre-agent-lab"
}

variable "github_repo" {
  type    = string
  default = "wanniarachchichaluka/sre-agent-lab-2026-12-04"
}

variable "instance_type" {
  type    = string
  default = "t3.large"
}

variable "bedrock_model_arn" {
  type    = string
  default = "Bedrock model ARN to allow invocation (need to fill this later when using Bedrock)"
}
