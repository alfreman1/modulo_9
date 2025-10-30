@echo off
REM Script para limpiar el despliegue de Kubernetes en Windows
REM Este script elimina todos los recursos del proyecto

echo 🧹 Limpiando despliegue de Kubernetes...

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

REM Confirmar eliminación
echo ⚠️  Esto eliminará TODOS los recursos del proyecto 'productos-app'
set /p confirm="¿Estás seguro? (y/N): "
if /i not "%confirm%"=="y" (
    echo Operación cancelada
    exit /b 1
)

REM Eliminar recursos específicos
echo 🗑️  Eliminando recursos específicos...
kubectl delete -f k8s-manifests/ --ignore-not-found=true

REM Eliminar namespace completo
echo 🗑️  Eliminando namespace completo...
kubectl delete namespace productos-app --ignore-not-found=true

REM Esperar a que se complete la eliminación
echo ⏳ Esperando a que se complete la eliminación...
timeout /t 10 /nobreak >nul

REM Verificar que el namespace se eliminó
kubectl get namespace productos-app >nul 2>&1
if errorlevel 1 (
    echo ✅ Namespace eliminado exitosamente
) else (
    echo ⚠️  El namespace aún existe, puede estar en proceso de eliminación
)

REM Limpiar imágenes de minikube (opcional)
minikube status >nul 2>&1
if not errorlevel 1 (
    echo 🧹 Limpiando imágenes de minikube...
    minikube image rm frontend:latest >nul 2>&1
    minikube image rm api-gateway:latest >nul 2>&1
    minikube image rm auth-service:latest >nul 2>&1
    minikube image rm product-service:latest >nul 2>&1
    echo ✅ Imágenes de minikube limpiadas
)

echo ✅ Limpieza completada!
echo.
echo 📋 Verificación:
echo - Namespace eliminado: kubectl get namespaces ^| findstr productos-app
echo - Recursos eliminados: kubectl get all --all-namespaces ^| findstr productos

pause




