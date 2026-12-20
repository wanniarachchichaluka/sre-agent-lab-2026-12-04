data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "k3s_node" {
  name               = "${var.project}-k3s-node-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
  tags               = { Project = var.project }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.k3s_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "bedrock_invoke" {
  count = var.bedrock_model_arn != "" ? 1 : 0
  statement {
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = [var.bedrock_model_arn]
  }
}

resource "aws_iam_instance_profile" "k3s_node" {
  name = "${var.project}-k3s-node-profile"
  role = aws_iam_role.k3s_node.name
}

resource "aws_iam_role_policy" "bedrock_invoke" {
  count  = var.bedrock_model_arn != "" ? 1 : 0
  name   = "${var.project}-bedrock-invoke"
  role   = aws_iam_role.k3s_node.id
  policy = data.aws_iam_policy_document.bedrock_invoke[0].json
}
