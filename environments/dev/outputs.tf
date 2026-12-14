output "vpc_id" {
  description = "ID de la VPC de datos. Input de la próxima pre-entrega."
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "IDs de las subredes privadas, por zona de disponibilidad."
  value       = module.network.private_subnet_ids
}

output "s3_endpoint_id" {
  description = "ID del Gateway Endpoint de S3."
  value       = module.network.s3_endpoint_id
}

output "bucket_arns" {
  description = "ARN de cada capa del data lake."
  value       = module.data_lake.bucket_arns
}

output "procesamiento_role_arn" {
  description = "ARN del rol de ejecución (Lambda / Flink)."
  value       = module.identity.procesamiento_role_arn
}

output "auditoria_role_arn" {
  description = "ARN del rol de auditoría de solo lectura."
  value       = module.identity.auditoria_role_arn
}
