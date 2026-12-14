variable "name_prefix" {
  description = "Prefijo de nombres, p. ej. pulso-dev"
  type        = string
}

variable "data_bucket_arn" {
  description = "ARN del bucket donde escribe el procesamiento"
  type        = string
}

variable "allowed_prefix" {
  description = "Prefijo (sin barra inicial, con barra final) al que se limita el acceso, p. ej. eventos/"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9_-]+/$", var.allowed_prefix))
    error_message = "allowed_prefix debe terminar en '/' y no empezar con '/', p. ej. silver/."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
