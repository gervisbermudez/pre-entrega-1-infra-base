# Pulso · Plataforma de datos — Infraestructura base (Pre-entrega 1)

Infraestructura como código para el entorno **dev** de la plataforma de datos de Pulso
(e-commerce ficticio). Corre contra **LocalStack**: no hace falta cuenta de AWS.

## Qué crea

| Módulo | Recursos |
|---|---|
| `bootstrap/` | Bucket del state remoto (versionado, cifrado SSE-S3, sin acceso público, `prevent_destroy`) y tabla DynamoDB `pulso-tfstate-lock` para el lock. Terraform 1.11+ depreca `dynamodb_table` a favor de `use_lockfile`; esta entrega usa DynamoDB porque el enunciado lo pide |
| `modules/network` | VPC de datos, 2 subredes privadas en AZ distintas, tabla de ruteo privada sin salida a internet, **Gateway Endpoint de S3** asociado a esa tabla |
| `modules/s3_data_lake` | Buckets `bronze`, `silver`, `gold` con cifrado, bloqueo de acceso público y versionado configurable |
| `modules/identity` | Rol de **procesamiento** (Lambda / Flink) con `s3:ListBucket`, `s3:GetObject` y `s3:PutObject` solo sobre `silver/eventos/*`, y rol de **auditoría** de solo lectura (`SecurityAudit`) |

Los outputs de `environments/dev` (`vpc_id`, `private_subnet_ids`, ARNs de los roles) son el contrato para la próxima pre-entrega.

## Requisitos

- Docker en ejecución, con al menos 8 GB de RAM si vas a levantar también Postgres y Flink
- Terraform **>= 1.11**
- AWS CLI v2
- Python 3.10+ y `tflocal`: `pip install terraform-local`
- Cuenta gratuita de LocalStack y su Auth Token

## Cómo levantarlo

```bash
cp .env.example .env
# completar LOCALSTACK_AUTH_TOKEN en .env (no se commitea)

docker compose up -d
curl -s localhost:4566/_localstack/health
# s3, dynamodb, iam, ec2 y sts tienen que figurar como "available" o "running"
```

`docker compose up -d` levanta LocalStack, PostgreSQL y el clúster de Flink.
Para esta pre-entrega alcanza con LocalStack: `docker compose up -d localstack`.

```bash
# Bucket y tabla de lock (state local, una sola vez).
# El bloque backend no acepta variables: el nombre de la tabla tiene que
# coincidir con dynamodb_table en environments/dev/backend.tf.
cd bootstrap
tflocal init
tflocal apply

# Entorno dev (state remoto en S3, lock en DynamoDB, cifrado SSE)
cd ../environments/dev
tflocal init
tflocal plan -out=dev.tfplan
tflocal apply dev.tfplan
tflocal output
```

La salida de `tflocal plan`, `tflocal apply` y del Gateway Endpoint está en [PLAN_OUTPUT.md](PLAN_OUTPUT.md).

## Verificación rápida

```bash
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
alias awsls='aws --endpoint-url=http://localhost:4566'

awsls s3 ls                                          # tfstate + bronze/silver/gold
awsls s3api get-bucket-encryption --bucket pulso-tfstate-dev
awsls dynamodb list-tables
awsls ec2 describe-vpc-endpoints
```

El endpoint tiene que ser `Gateway` y el servicio `com.amazonaws.us-east-1.s3`.
No hay Internet Gateway ni ruta `0.0.0.0/0`: las subredes no salen a internet.

## Limpieza

```bash
cd environments/dev && tflocal destroy
```

El bucket del state tiene `prevent_destroy`. Para borrarlo hay que sacar ese
lifecycle y volver a aplicar, o tirar el contenedor de LocalStack
(`docker compose down`). LocalStack Hobby no persiste datos entre reinicios
del contenedor: si lo reiniciás, volvé a correr `bootstrap` y después
`tflocal init -reconfigure` en `environments/dev`.

## Reutilizar en otro entorno

`modules/network`, `modules/identity` y `modules/s3_data_lake` no tienen nombres
ni CIDRs fijos: reciben `name_prefix`, CIDRs y el ARN del bucket. Un entorno
`prod` es otra carpeta en `environments/` que llama a los mismos módulos con
otros `terraform.tfvars` y otro backend.
