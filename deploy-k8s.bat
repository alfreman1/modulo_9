@echo off
REM Script de despliegue automático en Kubernetes para Windows
REM Este script automatiza todo el proceso de despliegue

setlocal enabledelayedexpansion

echo 🚀 Iniciando despliegue en Kubernetes...

REM Verificar que kubectl está disponible
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl no está instalado o no está en el PATH
    exit /b 1
)

REM Verificar que el cluster está disponible
kubectl cluster-info >nul 2>&1
if errorlevel 1 (
    echo ❌ No se puede conectar al cluster de Kubernetes
    exit /b 1
)

echo ✅ Cluster de Kubernetes conectado

REM Paso 1: Construir imágenes Docker
echo 📦 Construyendo imágenes Docker...
docker build -t frontend:latest ./frontend
if errorlevel 1 (
    echo ❌ Error construyendo imagen frontend
    exit /b 1
)

docker build -t api-gateway:latest ./api-gateway
if errorlevel 1 (
    echo ❌ Error construyendo imagen api-gateway
    exit /b 1
)

docker build -t auth-service:latest ./auth-service
if errorlevel 1 (
    echo ❌ Error construyendo imagen auth-service
    exit /b 1
)

docker build -t product-service:latest ./product-service
if errorlevel 1 (
    echo ❌ Error construyendo imagen product-service
    exit /b 1
)

echo ✅ Imágenes Docker construidas

REM Paso 2: Cargar imágenes en minikube (si está disponible)
minikube status >nul 2>&1
if not errorlevel 1 (
    echo 📤 Cargando imágenes en minikube...
    minikube image load frontend:latest
    minikube image load api-gateway:latest
    minikube image load auth-service:latest
    minikube image load product-service:latest
    echo ✅ Imágenes cargadas en minikube
)

REM Paso 3: Crear namespace
echo 🏗️  Creando namespace...
kubectl apply -f k8s-manifests/namespace.yaml
echo ✅ Namespace creado

REM Paso 4: Desplegar PostgreSQL
echo 🐘 Desplegando PostgreSQL...
kubectl apply -f k8s-manifests/postgres.yaml

REM Esperar a que PostgreSQL esté listo
echo ⏳ Esperando a que PostgreSQL esté listo...
kubectl wait --for=condition=ready pod -l app=postgres -n productos-app --timeout=300s
echo ✅ PostgreSQL desplegado y listo

REM Paso 5: Desplegar servicios de aplicación
echo 🚀 Desplegando servicios de aplicación...
kubectl apply -f k8s-manifests/auth-service.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/api-gateway.yaml
kubectl apply -f k8s-manifests/frontend.yaml
echo ✅ Servicios de aplicación desplegados

REM Paso 6: Desplegar Ingress (opcional)
if exist "k8s-manifests\ingress.yaml" (
    echo 🌐 Desplegando Ingress...
    kubectl apply -f k8s-manifests/ingress.yaml
    echo ✅ Ingress desplegado
)

REM Paso 7: Verificar despliegue
echo 🔍 Verificando despliegue...
kubectl get pods -n productos-app

REM Paso 8: Crear script de port forwarding
echo 🔗 Creando script de port forwarding...
(
echo @echo off
echo echo 🔗 Iniciando port forwarding...
echo echo Frontend: http://localhost:3000
echo echo API Gateway: http://localhost:3001
echo echo.
echo echo Presiona Ctrl+C para detener
echo echo.
echo start /b kubectl port-forward -n productos-app service/frontend 3000:3000
echo start /b kubectl port-forward -n productos-app service/api-gateway 3001:3001
echo pause
) > port-forward.bat

echo ✅ Despliegue completado!
echo.
echo 📋 Próximos pasos:
echo 1. Ejecuta 'port-forward.bat' para acceder a la aplicación
echo 2. Abre http://localhost:3000 en tu navegador
echo 3. Usa 'kubectl get pods -n productos-app' para verificar el estado
echo.
echo 🔧 Comandos útiles:
echo - Ver logs: kubectl logs -f deployment/[service-name] -n productos-app
echo - Escalar: kubectl scale deployment/[service-name] --replicas=3 -n productos-app
echo - Eliminar: kubectl delete namespace productos-app

pause




