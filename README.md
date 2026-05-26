# Punto 1 — Deploy FastAPI en AWS Lambda (Container Image)

## Estructura del proyecto

```
punto1/
├── app.py              # Aplicación FastAPI + Mangum (copiada del zip)
├── requirements.txt    # Dependencias (copiada del zip)
├── Dockerfile          # Imagen compatible con AWS Lambda
├── deploy.sh           # Script para construir y subir a ECR
└── README.md           # Este archivo
```

---

## Paso 0 — Prerequisitos en WSL

```bash
# Verificar que AWS CLI está configurado
aws configure        # Ingresar Access Key, Secret Key, región (us-east-1)

# Verificar Docker corriendo
docker ps
```

---

## Paso 1 — Copiar archivos del profesor

Copia `app.py` y `requirements.txt` del zip del profesor dentro de esta carpeta.

---

## Paso 2 — Ejecutar el script de despliegue (puntos b y c)

```bash
chmod +x deploy.sh
./deploy.sh
```

El script:
1. Crea el repositorio ECR si no existe
2. Hace login a ECR
3. Construye la imagen con tag `latest`
4. Sube la imagen a ECR

📸 **Captura aquí**: ejecución del script y la imagen en ECR (consola AWS → ECR → Repositories → lambda-final)

---

## Paso 3 — Crear la función Lambda (punto d)

```bash
# Variable con tu URI de ECR (reemplaza ACCOUNT_ID)
ECR_IMAGE="ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/lambda-final:latest"

# Crear la función Lambda
aws lambda create-function \
  --function-name lambda-final \
  --package-type Image \
  --code ImageUri=$ECR_IMAGE \
  --role arn:aws:iam::ACCOUNT_ID:role/LabRole \
  --region us-east-1 \
  --timeout 30 \
  --memory-size 512
```

> ⚠️ Reemplaza `ACCOUNT_ID` con tu número de cuenta y verifica el nombre del rol IAM  
> (en cuentas Academy suele llamarse `LabRole`).

Esperar a que el estado sea `Active`:
```bash
aws lambda get-function --function-name lambda-final --region us-east-1
```

---

## Paso 4 — Crear Function URL (punto e)

```bash
aws lambda create-function-url-config \
  --function-name lambda-final \
  --auth-type NONE \
  --region us-east-1
```

Agregar permisos públicos:
```bash
aws lambda add-permission \
  --function-name lambda-final \
  --statement-id AllowPublicAccess \
  --action lambda:InvokeFunctionUrl \
  --principal "*" \
  --function-url-auth-type NONE \
  --region us-east-1
```

Obtener la URL:
```bash
aws lambda get-function-url-config \
  --function-name lambda-final \
  --region us-east-1 \
  --query FunctionUrl \
  --output text
```

📸 **Captura aquí**: configuración de la Function URL en la consola AWS

---

## Paso 5 — Probar con curl (punto f)

```bash
# Reemplaza URL por la obtenida en el paso anterior
URL="https://XXXXXXXXXX.lambda-url.us-east-1.on.aws"

# Endpoint raíz
curl $URL/

# Endpoint hello
curl "$URL/api/hello?name=TuNombre"
```

Respuesta esperada:
```json
{"message": "Hola, TuNombre! Bienvenido a FastAPI en Lambda."}
```

📸 **Captura aquí**: salida del curl en la terminal
