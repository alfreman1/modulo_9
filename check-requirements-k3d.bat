@echo off
REM Script de verificación de requisitos para k3d en Windows
REM Este script verifica que todas las herramientas necesarias estén instaladas

echo 🔍 Verificando requisitos para despliegue con k3d...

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

REM Verificar k3d
k3d version >nul 2>&1
if errorlevel 1 (
    echo ❌ k3d: NO INSTALADO
    set /a ERRORS+=1
) else (
    for /f "tokens=*" %%i in ('k3d version --short 2^>nul') do echo ✅ k3d: %%i
)

REM Verificar kubectl (opcional)
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ⚠️  kubectl: NO INSTALADO (opcional)
) else (
    for /f "tokens=*" %%i in ('kubectl version --client --short 2^>nul') do echo ✅ kubectl: %%i
)

REM Verificar helm (opcional)
helm version >nul 2>&1
if errorlevel 1 (
    echo ⚠️  Helm: NO INSTALADO (opcional)
) else (
    for /f "tokens=*" %%i in ('helm version --short 2^>nul') do echo ✅ Helm: %%i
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

REM Verificar archivos de entorno
if exist "frontend\env.production" (
    echo ✅ Frontend env.production: Encontrado
) else (
    echo ❌ Frontend env.production: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "api-gateway\env.production" (
    echo ✅ API Gateway env.production: Encontrado
) else (
    echo ❌ API Gateway env.production: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "auth-service\env.production" (
    echo ✅ Auth Service env.production: Encontrado
) else (
    echo ❌ Auth Service env.production: NO ENCONTRADO
    set /a ERRORS+=1
)

if exist "product-service\env.production" (
    echo ✅ Product Service env.production: Encontrado
) else (
    echo ❌ Product Service env.production: NO ENCONTRADO
    set /a ERRORS+=1
)

echo.
echo 🐳 Verificando Docker...

REM Verificar que Docker está ejecutándose
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker: NO EJECUTÁNDOSE
    set /a ERRORS+=1
) else (
    echo ✅ Docker: Ejecutándose
)

echo.
echo 🌐 Verificando clusters k3d existentes...

REM Verificar clusters k3d existentes
k3d cluster list >nul 2>&1
if errorlevel 1 (
    echo ⚠️  No se pudo verificar clusters k3d existentes
) else (
    for /f %%i in ('k3d cluster list --no-headers 2^>nul ^| find /c /v ""') do set CLUSTER_COUNT=%%i
    if %CLUSTER_COUNT% gtr 0 (
        echo ⚠️  Hay %CLUSTER_COUNT% cluster(s) k3d existente(s)
        k3d cluster list
        echo.
        echo ℹ️  Considera eliminar clusters existentes si planeas crear uno nuevo
    ) else (
        echo ✅ No hay clusters k3d existentes
    )
)

echo.
echo 📊 Resumen de verificación:

if %ERRORS%==0 (
    echo 🎉 Todos los requisitos están cumplidos!
    echo.
    echo 🚀 Puedes proceder con el despliegue usando k3d:
    echo    deploy-k3d.bat
    echo.
    echo 💡 Ventajas de k3d:
    echo    - ⚡ Más rápido que Minikube
    echo    - 💚 Menor consumo de recursos
    echo    - 🔗 Acceso directo a puertos (sin port-forwarding)
    echo    - 🐳 Basado en Docker
) else (
    echo ❌ Se encontraron %ERRORS% error(es)
    echo.
    echo 🔧 Pasos para resolver los problemas:
    echo.
    echo 1. Instalar Docker Desktop para Windows
    echo    https://docs.docker.com/desktop/windows/install/
    echo.
    echo 2. Instalar k3d:
    echo    - Con Chocolatey: choco install k3d
    echo    - Con Scoop: scoop install k3d
    echo    - Descarga directa: https://github.com/k3d-io/k3d/releases
    echo.
    echo 3. Iniciar Docker Desktop
    echo.
    echo 4. Ejecutar este script nuevamente después de resolver los problemas
)

pause
