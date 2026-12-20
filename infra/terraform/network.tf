data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "k3s" {
  #checkov:skip=CKV_AWS_382:Zero-inbound design requires all outbound for SSM/GHCR/Bedrock
  name        = "${var.project}-k3s-sg"
  description = "Zero inbound, all outbound for k3s node (SSM only access)"
  vpc_id      = data.aws_vpc.default.id

  egress {
    description = "Allow all outbound (SSM, GHCR, Bedrock)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project}-k3s-sg"
    Project = var.project
  }
}
