data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "k3s" {
  #checkov:skip=CKV_AWS_88:Intentional - public IP required for outbound SSM/GHCR/Bedrock access
  #checkov:skip=CKV_AWS_126:Detailed monitoring not needed for a short-lived lab instance
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  ebs_optimized          = true
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.k3s.id]
  iam_instance_profile   = aws_iam_instance_profile.k3s_node.name

  associate_public_ip_address = true

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required" # IMDSv2 required
  }

  user_data = <<-EOF
    #!/bin/bash
    curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --disable traefik --disable servicelb --write-kubeconfig-mode 644" sh -
  EOF

  tags = {
    Name    = "${var.project}-k3s"
    Project = var.project
  }
}
