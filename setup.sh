#!/bin/bash

# Script de configuración inicial para el proyecto de microservicios
# Este script configura las variables de entorno para desarrollo local

echo "🚀 Configurando proyecto de microservicios..."

# Crear archivos .env desde los ejemplos
echo "📝 Creando archivos de configuración..."

if [ -f "frontend/env.example" ]; then
    cp frontend/env.example frontend/.env
    echo "✅ Frontend .env creado"
else
    echo "❌ No se encontró frontend/env.example"
fi

if [ -f "api-gateway/env.example" ]; then
    cp api-gateway/env.example api-gateway/.env
    echo "✅ API Gateway .env creado"
else
    echo "❌ No se encontró api-gateway/env.example"
fi

if [ -f "auth-service/env.example" ]; then
    cp auth-service/env.example auth-service/.env
    echo "✅ Auth Service .env creado"
else
    echo "❌ No se encontró auth-service/env.example"
fi

if [ -f "product-service/env.example" ]; then
    cp product-service/env.example product-service/.env
    echo "✅ Product Service .env creado"
else
    echo "❌ No se encontró product-service/env.example"
fi

echo ""
echo "🔧 Configuración completada!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Revisa y modifica los archivos .env según tu configuración"
echo "2. Para desarrollo local: docker-compose -f docker-compose.dev.yml up -d"
echo "3. Para todo el stack: docker-compose up --build"
echo ""
echo "⚠️  Importante:"
echo "- Cambia JWT_SECRET en auth-service/.env para producción"
echo "- Verifica las URLs de la base de datos en cada servicio"
echo "- Los archivos .env están en .gitignore y no se versionan"




