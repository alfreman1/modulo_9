#!/bin/bash

# Script para limpiar el despliegue de k3d
# Este script elimina el cluster k3d y todos los recursos

echo "🧹 Limpiando despliegue de k3d..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Verificar que k3d está disponible
if ! command -v k3d &> /dev/null; then
    print_error "k3d no está instalado o no está en el PATH"
    exit 1
fi

# Configurar variables
CLUSTER_NAME="productos-cluster"

# Confirmar eliminación
print_warning "Esto eliminará el cluster k3d '$CLUSTER_NAME' y TODOS sus recursos"
read -p "¿Estás seguro? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Operación cancelada"
    exit 1
fi

# Verificar que el cluster existe
if ! k3d cluster list | grep -q $CLUSTER_NAME; then
    print_warning "El cluster '$CLUSTER_NAME' no existe"
    exit 0
fi

# Eliminar cluster k3d (esto elimina todo)
echo "🗑️  Eliminando cluster k3d..."
k3d cluster delete $CLUSTER_NAME

# Verificar que el cluster se eliminó
if ! k3d cluster list | grep -q $CLUSTER_NAME; then
    print_status "Cluster k3d eliminado exitosamente"
else
    print_warning "El cluster aún existe, puede estar en proceso de eliminación"
fi

# Limpiar imágenes Docker locales (opcional)
read -p "¿Eliminar también las imágenes Docker locales? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🧹 Limpiando imágenes Docker locales..."
    docker rmi frontend:latest 2>/dev/null || true
    docker rmi api-gateway:latest 2>/dev/null || true
    docker rmi auth-service:latest 2>/dev/null || true
    docker rmi product-service:latest 2>/dev/null || true
    print_status "Imágenes Docker locales limpiadas"
fi

print_status "Limpieza completada!"
echo ""
echo "📋 Verificación:"
echo "- Clusters k3d: k3d cluster list"
echo "- Imágenes Docker: docker images | grep productos"




