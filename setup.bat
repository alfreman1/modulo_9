@echo off
REM Script de configuración inicial para el proyecto de microservicios
REM Este script configura las variables de entorno para desarrollo local

echo 🚀 Configurando proyecto de microservicios...

REM Crear archivos .env desde los ejemplos
echo 📝 Creando archivos de configuración...

if exist "frontend\env.example" (
    copy "frontend\env.example" "frontend\.env"
    echo ✅ Frontend .env creado
) else (
    echo ❌ No se encontró frontend\env.example
)

if exist "api-gateway\env.example" (
    copy "api-gateway\env.example" "api-gateway\.env"
    echo ✅ API Gateway .env creado
) else (
    echo ❌ No se encontró api-gateway\env.example
)

if exist "auth-service\env.example" (
    copy "auth-service\env.example" "auth-service\.env"
    echo ✅ Auth Service .env creado
) else (
    echo ❌ No se encontró auth-service\env.example
)

if exist "product-service\env.example" (
    copy "product-service\env.example" "product-service\.env"
    echo ✅ Product Service .env creado
) else (
    echo ❌ No se encontró product-service\env.example
)

echo.
echo 🔧 Configuración completada!
echo.
echo 📋 Próximos pasos:
echo 1. Revisa y modifica los archivos .env según tu configuración
echo 2. Para desarrollo local: docker-compose -f docker-compose.dev.yml up -d
echo 3. Para todo el stack: docker-compose up --build
echo.
echo ⚠️  Importante:
echo - Cambia JWT_SECRET en auth-service\.env para producción
echo - Verifica las URLs de la base de datos en cada servicio
echo - Los archivos .env están en .gitignore y no se versionan

pause




