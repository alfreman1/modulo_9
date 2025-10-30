@echo off
REM Script de despliegue automático con k3d para Windows
REM Este script automatiza todo el proceso de despliegue usando k3d

setlocal enabledelayedexpansion

echo 🚀 Iniciando despliegue con k3d...

REM Verificar que k3d está disponible
k3d version >nul 2>&1
if errorlevel 1 (
    echo ❌ k3d no está instalado. Instálalo desde: https://k3d.io/
    exit /b 1
)

REM Verificar que Docker está disponible
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker no está instalado o no está en el PATH
    exit /b 1
)

echo ✅ k3d y Docker están disponibles

REM Configurar variables
set CLUSTER_NAME=productos-cluster
set NAMESPACE=productos-app

REM Paso 1: Crear cluster k3d
echo 🏗️  Creando cluster k3d...
k3d cluster create %CLUSTER_NAME% --port "3000:3000@loadbalancer" --port "3001:3001@loadbalancer" --port "3002:3002@loadbalancer" --port "3003:3003@loadbalancer" --wait
if errorlevel 1 (
    echo ❌ Error creando cluster k3d
    exit /b 1
)

echo ✅ Cluster k3d creado: %CLUSTER_NAME%

REM Configurar kubectl para usar el cluster k3d
kubectl config use-context k3d-%CLUSTER_NAME%
echo ✅ Contexto de kubectl configurado

REM Paso 2: Construir imágenes Docker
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

REM Paso 3: Importar imágenes al cluster k3d
echo 📤 Importando imágenes al cluster k3d...
k3d image import frontend:latest -c %CLUSTER_NAME%
k3d image import api-gateway:latest -c %CLUSTER_NAME%
k3d image import auth-service:latest -c %CLUSTER_NAME%
k3d image import product-service:latest -c %CLUSTER_NAME%
echo ✅ Imágenes importadas al cluster k3d

REM Paso 4: Crear namespace
echo 🏗️  Creando namespace...
kubectl apply -f k8s-manifests/namespace.yaml
echo ✅ Namespace creado: %NAMESPACE%

REM Paso 5: Desplegar PostgreSQL
echo 🐘 Desplegando PostgreSQL...
kubectl apply -f k8s-manifests/postgres.yaml

REM Esperar a que PostgreSQL esté listo
echo ⏳ Esperando a que PostgreSQL esté listo...
kubectl wait --for=condition=ready pod -l app=postgres -n %NAMESPACE% --timeout=300s
echo ✅ PostgreSQL desplegado y listo

REM Paso 6: Desplegar servicios de aplicación
echo 🚀 Desplegando servicios de aplicación...
kubectl apply -f k8s-manifests/auth-service.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/api-gateway.yaml
kubectl apply -f k8s-manifests/frontend.yaml
echo ✅ Servicios de aplicación desplegados

REM Paso 7: Desplegar Ingress (opcional)
if exist "k8s-manifests\ingress.yaml" (
    echo 🌐 Desplegando Ingress...
    kubectl apply -f k8s-manifests/ingress.yaml
    echo ✅ Ingress desplegado
)

REM Paso 8: Verificar despliegue
echo 🔍 Verificando despliegue...
kubectl get pods -n %NAMESPACE%

REM Paso 9: Mostrar información de acceso
echo.
echo ✅ Despliegue completado!
echo.
echo ℹ️  🌐 Acceso a la aplicación:
echo    Frontend: http://localhost:3000
echo    API Gateway: http://localhost:3001
echo    Auth Service: http://localhost:3002
echo    Product Service: http://localhost:3003
echo.
echo ℹ️  🔧 Comandos útiles:
echo    Ver pods: kubectl get pods -n %NAMESPACE%
echo    Ver logs: kubectl logs -f deployment/[service-name] -n %NAMESPACE%
echo    Escalar: kubectl scale deployment/[service-name] --replicas=3 -n %NAMESPACE%
echo    Eliminar cluster: k3d cluster delete %CLUSTER_NAME%
echo.
echo ℹ️  📊 Dashboard de Kubernetes:
echo    kubectl proxy
echo    Luego abrir: http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/
echo.
echo ⚠️  Nota: Las aplicaciones están disponibles directamente en los puertos configurados
echo ⚠️  No necesitas port-forwarding con k3d!

pause
