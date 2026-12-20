output "instance_id" {
  value = aws_instance.k3s.id
}

output "k3s_instance_profile" {
  value = aws_iam_instance_profile.k3s_node.name
}

output "gha_terraform_plan_role_arn" {
  value = aws_iam_role.gha_terraform_plan.arn
}
