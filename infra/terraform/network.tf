data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "defualt" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "k3s" {
  name        = "${var.project}-k3s-sg"
  description = "Zero inbound, all outbound for k3s node (SSM only accss)"
  vpc_id      = data.aws_vpc.default.id

  egress {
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
