#!/bin/bash

# Script de despliegue automático en Kubernetes
# Este script automatiza todo el proceso de despliegue

set -e  # Salir si hay algún error

echo "🚀 Iniciando despliegue en Kubernetes..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

print_status "Cluster de Kubernetes conectado"

# Paso 1: Construir imágenes Docker
echo "📦 Construyendo imágenes Docker..."
docker build -t frontend:latest ./frontend
docker build -t api-gateway:latest ./api-gateway
docker build -t auth-service:latest ./auth-service
docker build -t product-service:latest ./product-service
print_status "Imágenes Docker construidas"

# Paso 2: Cargar imágenes en minikube (si está disponible)
if command -v minikube &> /dev/null && minikube status &> /dev/null; then
    echo "📤 Cargando imágenes en minikube..."
    minikube image load frontend:latest
    minikube image load api-gateway:latest
    minikube image load auth-service:latest
    minikube image load product-service:latest
    print_status "Imágenes cargadas en minikube"
fi

# Paso 3: Crear namespace
echo "🏗️  Creando namespace..."
kubectl apply -f k8s-manifests/namespace.yaml
print_status "Namespace creado"

# Paso 4: Desplegar PostgreSQL
echo "🐘 Desplegando PostgreSQL..."
kubectl apply -f k8s-manifests/postgres.yaml

# Esperar a que PostgreSQL esté listo
echo "⏳ Esperando a que PostgreSQL esté listo..."
kubectl wait --for=condition=ready pod -l app=postgres -n productos-app --timeout=300s
print_status "PostgreSQL desplegado y listo"

# Paso 5: Desplegar servicios de aplicación
echo "🚀 Desplegando servicios de aplicación..."
kubectl apply -f k8s-manifests/auth-service.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/api-gateway.yaml
kubectl apply -f k8s-manifests/frontend.yaml
print_status "Servicios de aplicación desplegados"

# Paso 6: Desplegar Ingress (opcional)
if [ -f "k8s-manifests/ingress.yaml" ]; then
    echo "🌐 Desplegando Ingress..."
    kubectl apply -f k8s-manifests/ingress.yaml
    print_status "Ingress desplegado"
fi

# Paso 7: Verificar despliegue
echo "🔍 Verificando despliegue..."
kubectl get pods -n productos-app

# Paso 8: Configurar port forwarding
echo "🔗 Configurando port forwarding..."
print_warning "Ejecutando port forwarding en segundo plano..."

# Crear script de port forwarding
cat > port-forward.sh << 'EOF'
#!/bin/bash
echo "🔗 Iniciando port forwarding..."
echo "Frontend: http://localhost:3000"
echo "API Gateway: http://localhost:3001"
echo ""
echo "Presiona Ctrl+C para detener"

kubectl port-forward -n productos-app service/frontend 3000:3000 &
kubectl port-forward -n productos-app service/api-gateway 3001:3001 &

# Esperar a que el usuario presione Ctrl+C
wait
EOF

chmod +x port-forward.sh

print_status "Despliegue completado!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Ejecuta './port-forward.sh' para acceder a la aplicación"
echo "2. Abre http://localhost:3000 en tu navegador"
echo "3. Usa 'kubectl get pods -n productos-app' para verificar el estado"
echo ""
echo "🔧 Comandos útiles:"
echo "- Ver logs: kubectl logs -f deployment/[service-name] -n productos-app"
echo "- Escalar: kubectl scale deployment/[service-name] --replicas=3 -n productos-app"
echo "- Eliminar: kubectl delete namespace productos-app"




