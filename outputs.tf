output "controller_iam_role_arn" {
  description = "ARN da IAM Role usada pela controller do Karpenter (IRSA)"
  value       = aws_iam_role.karpenter_controller.arn
}

output "node_iam_role_arn" {
  description = "ARN da IAM Role usada pelos nós provisionados pelo Karpenter"
  value       = aws_iam_role.karpenter_node.arn
}

output "node_instance_profile_name" {
  description = "Nome do Instance Profile a referenciar em EC2NodeClass.spec.instanceProfile"
  value       = aws_iam_instance_profile.karpenter_node.name
}

output "interruption_queue_name" {
  description = "Nome da fila SQS de interrupção (settings.interruptionQueue)"
  value       = aws_sqs_queue.karpenter_interruption.name
}

output "helm_release_status" {
  description = "Status do release Helm do Karpenter"
  value       = helm_release.karpenter.status
}
