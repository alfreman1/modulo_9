@echo off
REM Script de verificación de requisitos para Kubernetes en Windows
REM Este script verifica que todas las herramientas necesarias estén instaladas

echo 🔍 Verificando requisitos para despliegue en Kubernetes...

set ERRORS=0

echo.
echo 📋 Verificando herramientas del sistema...

REM Verificar Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker: NO INSTALADO
    set /a ERRORS+=1
) else (
    for /f "tokens=*" %%i in ('docker --version') do echo ✅ Docker: %%i
)

REM Verificar kubectl
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl: NO INSTALADO
    set /a ERRORS+=1
) else (
    for /f "tokens=*" %%i in ('kubectl version --client --short 2^>nul') do echo ✅ kubectl: %%i
)

REM Verificar minikube (opcional)
minikube version >nul 2>&1
if errorlevel 1 (
    echo ⚠️  Minikube: NO INSTALADO (opcional)
) else (
    for /f "tokens=*" %%i in ('minikube version --short 2^>nul') do echo ✅ Minikube: %%i
)

echo.
echo 📁 Verificando archivos del proyecto...

REM Verificar archivos de manifiestos
if exist "k8s-manifests\namespace.yaml" (
    echo ✅ Namespace manifest: Encontrado
) else (
    echo ❌ Namespace manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "k8s-manifests\postgres.yaml" (
    echo ✅ PostgreSQL manifest: Encontrado
) else (
    echo ❌ PostgreSQL manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "k8s-manifests\auth-service.yaml" (
    echo ✅ Auth Service manifest: Encontrado
) else (
    echo ❌ Auth Service manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "k8s-manifests\product-service.yaml" (
    echo ✅ Product Service manifest: Encontrado
) else (
    echo ❌ Product Service manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "k8s-manifests\api-gateway.yaml" (
    echo ✅ API Gateway manifest: Encontrado
) else (
    echo ❌ API Gateway manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "k8s-manifests\frontend.yaml" (
    echo ✅ Frontend manifest: Encontrado
) else (
    echo ❌ Frontend manifest: NO ENCONTRADO
    set /a ERRORS+=1
)

REM Verificar Dockerfiles
if exist "frontend\Dockerfile" (
    echo ✅ Frontend Dockerfile: Encontrado
) else (
    echo ❌ Frontend Dockerfile: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "api-gateway\Dockerfile" (
    echo ✅ API Gateway Dockerfile: Encontrado
) else (
    echo ❌ API Gateway Dockerfile: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "auth-service\Dockerfile" (
    echo ✅ Auth Service Dockerfile: Encontrado
) else (
    echo ❌ Auth Service Dockerfile: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "product-service\Dockerfile" (
    echo ✅ Product Service Dockerfile: Encontrado
) else (
    echo ❌ Product Service Dockerfile: NO ENCONTRADO
    set /a ERRORS+=1
)

echo.
echo 🌐 Verificando conectividad del cluster...

REM Verificar conectividad con Kubernetes
kubectl cluster-info >nul 2>&1
if errorlevel 1 (
    echo ❌ Cluster de Kubernetes: NO CONECTADO
    set /a ERRORS+=1
) else (
    echo ✅ Cluster de Kubernetes: Conectado
    echo.
    echo 📊 Información del cluster:
    kubectl cluster-info
    echo.
    
    REM Verificar si hay un namespace existente
    kubectl get namespace productos-app >nul 2>&1
    if errorlevel 1 (
        echo ✅ Namespace 'productos-app' disponible
    ) else (
        echo ⚠️  Namespace 'productos-app' ya existe
        echo    Considera ejecutar cleanup-k8s.bat antes de desplegar
    )
)

echo.
echo 📊 Resumen de verificación:

if %ERRORS%==0 (
    echo 🎉 Todos los requisitos están cumplidos!
    echo.
    echo 🚀 Puedes proceder con el despliegue:
    echo    deploy-k8s.bat
) else (
    echo ❌ Se encontraron %ERRORS% error(es)
    echo.
    echo 🔧 Pasos para resolver los problemas:
    echo.
    echo 1. Instalar Docker Desktop para Windows
    echo    https://docs.docker.com/desktop/windows/install/
    echo.
    echo 2. Instalar kubectl
    echo    https://kubernetes.io/docs/tasks/tools/
    echo.
    echo 3. Configurar cluster de Kubernetes:
    echo    - Docker Desktop: Activar Kubernetes en configuración
    echo    - Minikube: minikube start
    echo.
    echo 4. Ejecutar este script nuevamente después de resolver los problemas
)

pause




