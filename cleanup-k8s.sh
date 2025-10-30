#!/bin/bash

# Script para limpiar el despliegue de Kubernetes
# Este script elimina todos los recursos del proyecto

echo "🧹 Limpiando despliegue de Kubernetes..."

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

# Verificar que kubectl está disponible
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl no está instalado o no está en el PATH"
    exit 1
fi

# Verificar que el cluster está disponible
if ! kubectl cluster-info &> /dev/null; then
    print_error "No se puede conectar al cluster de Kubernetes"
    exit 1
fi

# Confirmar eliminación
print_warning "Esto eliminará TODOS los recursos del proyecto 'productos-app'"
read -p "¿Estás seguro? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Operación cancelada"
    exit 1
fi

# Eliminar recursos específicos
echo "🗑️  Eliminando recursos específicos..."
kubectl delete -f k8s-manifests/ --ignore-not-found=true

# Eliminar namespace completo (esto elimina todo)
echo "🗑️  Eliminando namespace completo..."
kubectl delete namespace productos-app --ignore-not-found=true

# Esperar a que se complete la eliminación
echo "⏳ Esperando a que se complete la eliminación..."
kubectl wait --for=delete namespace/productos-app --timeout=60s 2>/dev/null || true

# Verificar que el namespace se eliminó
if ! kubectl get namespace productos-app &> /dev/null; then
    print_status "Namespace eliminado exitosamente"
else
    print_warning "El namespace aún existe, puede estar en proceso de eliminación"
fi

# Limpiar imágenes de minikube (opcional)
if command -v minikube &> /dev/null && minikube status &> /dev/null; then
    echo "🧹 Limpiando imágenes de minikube..."
    minikube image rm frontend:latest 2>/dev/null || true
    minikube image rm api-gateway:latest 2>/dev/null || true
    minikube image rm auth-service:latest 2>/dev/null || true
    minikube image rm product-service:latest 2>/dev/null || true
    print_status "Imágenes de minikube limpiadas"
fi

print_status "Limpieza completada!"
echo ""
echo "📋 Verificación:"
echo "- Namespace eliminado: kubectl get namespaces | grep productos-app"
echo "- Recursos eliminados: kubectl get all --all-namespaces | grep productos"




