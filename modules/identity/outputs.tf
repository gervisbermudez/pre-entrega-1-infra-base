output "procesamiento_role_arn" {
  description = "ARN del rol de ejecución para Lambda o Flink"
  value       = aws_iam_role.procesamiento.arn
}

output "auditoria_role_arn" {
  description = "ARN del rol de auditoría de solo lectura"
  value       = aws_iam_role.auditoria.arn
}
output "procesamiento_policy_json" {
  description = "Útil para revisar la política en clase"
  value       = data.aws_iam_policy_document.procesamiento_s3.json
}
