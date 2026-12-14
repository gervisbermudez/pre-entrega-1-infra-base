variable "region" {
  description = "Región AWS. En este lab LocalStack emula us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Nombre del entorno. Forma parte del prefijo de cada recurso."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment debe ser dev, staging o prod."
  }
}

variable "owner" {
  description = "Equipo dueño de la plataforma. Va como tag Owner."
  type        = string
}

variable "cost_center" {
  description = "Centro de costo para imputar la infraestructura. Va como tag CostCenter."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC de datos."
  type        = string
}

variable "private_subnets" {
  description = "Mapa AZ => CIDR de las subredes privadas. Mínimo dos AZ."
  type        = map(string)
}

variable "data_lake_buckets" {
  description = "Capas del data lake y si cada una lleva versionado."
  type        = map(object({ versioning_enabled = bool }))
}

variable "localstack_endpoint" {
  description = "Endpoint de LocalStack. En una cuenta AWS real este provider no se usa: se corre sin estos overrides."
  type        = string
  default     = "http://localhost:4566"
}
