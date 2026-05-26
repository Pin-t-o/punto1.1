#!/bin/bash

set -e  # Detener si cualquier comando falla

# ─── CONFIGURACIÓN ───────────────────────────────────────────────
AWS_REGION="us-east-1"                          # Cambia si usas otra región
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REPO_NAME="lambda-final"
IMAGE_TAG="latest"
ECR_URI="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$REPO_NAME"
# ─────────────────────────────────────────────────────────────────

echo "========================================"
echo " CUENTA AWS: $AWS_ACCOUNT_ID"
echo " REGIÓN:     $AWS_REGION"
echo " REPOSITORIO: $ECR_URI"
echo "========================================"

# 1. Crear repositorio ECR si no existe
echo ""
echo "[1/4] Verificando/creando repositorio en ECR..."
aws ecr describe-repositories --repository-names "$REPO_NAME" --region "$AWS_REGION" > /dev/null 2>&1 || \
  aws ecr create-repository --repository-name "$REPO_NAME" --region "$AWS_REGION"
echo "      OK - Repositorio listo."

# 2. Login a ECR
echo ""
echo "[2/4] Autenticando Docker con ECR..."
aws ecr get-login-password --region "$AWS_REGION" | \
  docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
echo "      OK - Login exitoso."

# 3. Construir imagen y asignar etiqueta latest
echo ""
echo "[3/4] Construyendo imagen Docker con tag 'latest'..."
docker build -t "$REPO_NAME:$IMAGE_TAG" .
echo "      OK - Imagen construida."

# 4. Etiquetar y subir a ECR
echo ""
echo "[4/4] Subiendo imagen a ECR..."
docker tag "$REPO_NAME:$IMAGE_TAG" "$ECR_URI:$IMAGE_TAG"
docker push "$ECR_URI:$IMAGE_TAG"
echo "      OK - Imagen publicada en ECR."

echo ""
echo "========================================"
echo " ✅ Despliegue completado exitosamente"
echo " URI de la imagen:"
echo " $ECR_URI:$IMAGE_TAG"
echo "========================================"
