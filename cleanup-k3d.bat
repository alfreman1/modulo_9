@echo off
REM Script para limpiar el despliegue de k3d en Windows
REM Este script elimina el cluster k3d y todos los recursos

echo 🧹 Limpiando despliegue de k3d...

REM Verificar que k3d está disponible
k3d version >nul 2>&1
if errorlevel 1 (
    echo ❌ k3d no está instalado o no está en el PATH
    exit /b 1
)

REM Configurar variables
set CLUSTER_NAME=productos-cluster

REM Confirmar eliminación
echo ⚠️  Esto eliminará el cluster k3d '%CLUSTER_NAME%' y TODOS sus recursos
set /p confirm="¿Estás seguro? (y/N): "
if /i not "%confirm%"=="y" (
    echo Operación cancelada
    exit /b 1
)

REM Verificar que el cluster existe
k3d cluster list | findstr %CLUSTER_NAME% >nul 2>&1
if errorlevel 1 (
    echo ⚠️  El cluster '%CLUSTER_NAME%' no existe
    exit /b 0
)

REM Eliminar cluster k3d
echo 🗑️  Eliminando cluster k3d...
k3d cluster delete %CLUSTER_NAME%

REM Verificar que el cluster se eliminó
k3d cluster list | findstr %CLUSTER_NAME% >nul 2>&1
if errorlevel 1 (
    echo ✅ Cluster k3d eliminado exitosamente
) else (
    echo ⚠️  El cluster aún existe, puede estar en proceso de eliminación
)

REM Limpiar imágenes Docker locales (opcional)
set /p clean_images="¿Eliminar también las imágenes Docker locales? (y/N): "
if /i "%clean_images%"=="y" (
    echo 🧹 Limpiando imágenes Docker locales...
    docker rmi frontend:latest >nul 2>&1
    docker rmi api-gateway:latest >nul 2>&1
    docker rmi auth-service:latest >nul 2>&1
    docker rmi product-service:latest >nul 2>&1
    echo ✅ Imágenes Docker locales limpiadas
)

echo ✅ Limpieza completada!
echo.
echo 📋 Verificación:
echo - Clusters k3d: k3d cluster list
echo - Imágenes Docker: docker images ^| findstr productos

pause




