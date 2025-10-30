#!/bin/bash

# Script de despliegue automático con k3d
# Este script automatiza todo el proceso de despliegue usando k3d

set -e  # Salir si hay algún error

echo "🚀 Iniciando despliegue con k3d..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir mensajes con color
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Verificar que k3d está disponible
if ! command -v k3d &> /dev/null; then
    print_error "k3d no está instalado. Instálalo desde: https://k3d.io/"
    exit 1
fi

# Verificar que Docker está disponible
if ! command -v docker &> /dev/null; then
    print_error "Docker no está instalado o no está en el PATH"
    exit 1
fi

print_status "k3d y Docker están disponibles"

# Configurar variables
CLUSTER_NAME="productos-cluster"
NAMESPACE="productos-app"

# Paso 1: Crear cluster k3d
echo "🏗️  Creando cluster k3d..."
k3d cluster create $CLUSTER_NAME \
    --port "3000:3000@loadbalancer" \
    --port "3001:3001@loadbalancer" \
    --port "3002:3002@loadbalancer" \
    --port "3003:3003@loadbalancer" \
    --wait

print_status "Cluster k3d creado: $CLUSTER_NAME"

# Configurar kubectl para usar el cluster k3d
kubectl config use-context k3d-$CLUSTER_NAME
print_status "Contexto de kubectl configurado"

# Paso 2: Construir imágenes Docker
echo "📦 Construyendo imágenes Docker..."
docker build -t frontend:latest ./frontend
docker build -t api-gateway:latest ./api-gateway
docker build -t auth-service:latest ./auth-service
docker build -t product-service:latest ./product-service
print_status "Imágenes Docker construidas"

# Paso 3: Importar imágenes al cluster k3d
echo "📤 Importando imágenes al cluster k3d..."
k3d image import frontend:latest -c $CLUSTER_NAME
k3d image import api-gateway:latest -c $CLUSTER_NAME
k3d image import auth-service:latest -c $CLUSTER_NAME
k3d image import product-service:latest -c $CLUSTER_NAME
print_status "Imágenes importadas al cluster k3d"

# Paso 4: Crear namespace
echo "🏗️  Creando namespace..."
kubectl apply -f k8s-manifests/namespace.yaml
print_status "Namespace creado: $NAMESPACE"

# Paso 5: Desplegar PostgreSQL
echo "🐘 Desplegando PostgreSQL..."
kubectl apply -f k8s-manifests/postgres.yaml

# Esperar a que PostgreSQL esté listo
echo "⏳ Esperando a que PostgreSQL esté listo..."
kubectl wait --for=condition=ready pod -l app=postgres -n $NAMESPACE --timeout=300s
print_status "PostgreSQL desplegado y listo"

# Paso 6: Desplegar servicios de aplicación
echo "🚀 Desplegando servicios de aplicación..."
kubectl apply -f k8s-manifests/auth-service.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/api-gateway.yaml
kubectl apply -f k8s-manifests/frontend.yaml
print_status "Servicios de aplicación desplegados"

# Paso 7: Desplegar Ingress (opcional)
if [ -f "k8s-manifests/ingress.yaml" ]; then
    echo "🌐 Desplegando Ingress..."
    kubectl apply -f k8s-manifests/ingress.yaml
    print_status "Ingress desplegado"
fi

# Paso 8: Verificar despliegue
echo "🔍 Verificando despliegue..."
kubectl get pods -n $NAMESPACE

# Paso 9: Mostrar información de acceso
echo ""
print_status "Despliegue completado!"
echo ""
print_info "🌐 Acceso a la aplicación:"
echo "   Frontend: http://localhost:3000"
echo "   API Gateway: http://localhost:3001"
echo "   Auth Service: http://localhost:3002"
echo "   Product Service: http://localhost:3003"
echo ""
print_info "🔧 Comandos útiles:"
echo "   Ver pods: kubectl get pods -n $NAMESPACE"
echo "   Ver logs: kubectl logs -f deployment/[service-name] -n $NAMESPACE"
echo "   Escalar: kubectl scale deployment/[service-name] --replicas=3 -n $NAMESPACE"
echo "   Eliminar cluster: k3d cluster delete $CLUSTER_NAME"
echo ""
print_info "📊 Dashboard de Kubernetes:"
echo "   kubectl proxy"
echo "   Luego abrir: http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/"
echo ""
print_warning "Nota: Las aplicaciones están disponibles directamente en los puertos configurados"
print_warning "No necesitas port-forwarding con k3d!"




