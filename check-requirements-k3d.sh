#!/bin/bash

# Script de verificación de requisitos para k3d
# Este script verifica que todas las herramientas necesarias estén instaladas

echo "🔍 Verificando requisitos para despliegue con k3d..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Contador de errores
ERRORS=0

# Función para verificar comandos
check_command() {
    local cmd=$1
    local name=$2
    local required=${3:-true}
    
    if command -v $cmd &> /dev/null; then
        local version=$($cmd --version 2>/dev/null | head -n1)
        echo -e "${GREEN}✅ $name: $version${NC}"
        return 0
    else
        if [ "$required" = true ]; then
            echo -e "${RED}❌ $name: NO INSTALADO${NC}"
            ERRORS=$((ERRORS + 1))
        else
            echo -e "${YELLOW}⚠️  $name: NO INSTALADO (opcional)${NC}"
        fi
        return 1
    fi
}

# Función para verificar archivos
check_file() {
    local file=$1
    local name=$2
    
    if [ -f "$file" ]; then
        echo -e "${GREEN}✅ $name: Encontrado${NC}"
        return 0
    else
        echo -e "${RED}❌ $name: NO ENCONTRADO${NC}"
        ERRORS=$((ERRORS + 1))
        return 1
    fi
}

echo ""
echo "📋 Verificando herramientas del sistema..."

# Verificar herramientas requeridas
check_command "docker" "Docker"
check_command "k3d" "k3d"

# Verificar herramientas opcionales
check_command "kubectl" "kubectl" false
check_command "helm" "Helm" false

echo ""
echo "📁 Verificando archivos del proyecto..."

# Verificar archivos de configuración
check_file "k8s-manifests/namespace.yaml" "Namespace manifest"
check_file "k8s-manifests/postgres.yaml" "PostgreSQL manifest"
check_file "k8s-manifests/auth-service.yaml" "Auth Service manifest"
check_file "k8s-manifests/product-service.yaml" "Product Service manifest"
check_file "k8s-manifests/api-gateway.yaml" "API Gateway manifest"
check_file "k8s-manifests/frontend.yaml" "Frontend manifest"

# Verificar Dockerfiles
check_file "frontend/Dockerfile" "Frontend Dockerfile"
check_file "api-gateway/Dockerfile" "API Gateway Dockerfile"
check_file "auth-service/Dockerfile" "Auth Service Dockerfile"
check_file "product-service/Dockerfile" "Product Service Dockerfile"

# Verificar archivos de entorno
check_file "frontend/env.production" "Frontend env.production"
check_file "api-gateway/env.production" "API Gateway env.production"
check_file "auth-service/env.production" "Auth Service env.production"
check_file "product-service/env.production" "Product Service env.production"

echo ""
echo "🐳 Verificando Docker..."

# Verificar que Docker está ejecutándose
if docker info &> /dev/null; then
    echo -e "${GREEN}✅ Docker: Ejecutándose${NC}"
else
    echo -e "${RED}❌ Docker: NO EJECUTÁNDOSE${NC}"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "🌐 Verificando clusters k3d existentes..."

# Verificar clusters k3d existentes
if k3d cluster list &> /dev/null; then
    local clusters=$(k3d cluster list --no-headers 2>/dev/null | wc -l)
    if [ "$clusters" -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Hay $clusters cluster(s) k3d existente(s)${NC}"
        k3d cluster list
        echo ""
        echo -e "${BLUE}ℹ️  Considera eliminar clusters existentes si planeas crear uno nuevo${NC}"
    else
        echo -e "${GREEN}✅ No hay clusters k3d existentes${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  No se pudo verificar clusters k3d existentes${NC}"
fi

echo ""
echo "📊 Resumen de verificación:"

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}🎉 Todos los requisitos están cumplidos!${NC}"
    echo ""
    echo "🚀 Puedes proceder con el despliegue usando k3d:"
    echo "   ./deploy-k3d.sh"
    echo ""
    echo "💡 Ventajas de k3d:"
    echo "   - ⚡ Más rápido que Minikube"
    echo "   - 💚 Menor consumo de recursos"
    echo "   - 🔗 Acceso directo a puertos (sin port-forwarding)"
    echo "   - 🐳 Basado en Docker"
    exit 0
else
    echo -e "${RED}❌ Se encontraron $ERRORS error(es)${NC}"
    echo ""
    echo "🔧 Pasos para resolver los problemas:"
    echo ""
    
    if ! command -v docker &> /dev/null; then
        echo "1. Instalar Docker:"
        echo "   - Linux: https://docs.docker.com/engine/install/"
        echo "   - macOS: https://docs.docker.com/desktop/mac/install/"
        echo "   - Windows: https://docs.docker.com/desktop/windows/install/"
        echo ""
    fi
    
    if ! command -v k3d &> /dev/null; then
        echo "2. Instalar k3d:"
        echo "   - Linux/macOS: curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash"
        echo "   - Windows: choco install k3d"
        echo "   - O descargar desde: https://github.com/k3d-io/k3d/releases"
        echo ""
    fi
    
    if ! docker info &> /dev/null; then
        echo "3. Iniciar Docker:"
        echo "   - Linux: sudo systemctl start docker"
        echo "   - macOS/Windows: Iniciar Docker Desktop"
        echo ""
    fi
    
    echo "4. Ejecutar este script nuevamente después de resolver los problemas"
    exit 1
fi




