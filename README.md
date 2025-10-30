# Proyecto de Microservicios con Kubernetes - Gestión de Productos

Este proyecto implementa una arquitectura de microservicios para la gestión de productos utilizando Kubernetes, con las siguientes tecnologías:

## Arquitectura

| Servicio            | Descripción                                                                                                           | Tecnología                                  |
| ------------------- | --------------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| **Frontend**        | Interfaz web para administrar productos (CRUD completo)                                                               | Vue 3 + TypeScript + PrimeVue + TailwindCSS |
| **API Gateway**     | Punto único de entrada; expone los endpoints al frontend y enruta hacia el microservicio de productos o autenticación | NestJS                                      |
| **Auth Service**    | Registro, login y validación de JWT                                                                                   | NestJS + Prisma + PostgreSQL                |
| **Product Service** | CRUD de productos (nombre, descripción, stock, precio)                                                                | NestJS + Prisma + PostgreSQL                |
| **Database Layer**  | Base de datos compartida (PostgreSQL)                                                                                 | PostgreSQL (en contenedor)                  |

## Estructura del Proyecto

```
project-root/
├── frontend/             # Vue 3 + PrimeVue
├── api-gateway/          # NestJS gateway
├── auth-service/         # Autenticación y JWT
├── product-service/      # CRUD de productos
├── k8s-manifests/        # Configuración de Kubernetes
├── docker-compose.yml    # Para desarrollo local completo
├── docker-compose.dev.yml # Solo PostgreSQL para desarrollo
└── README.md
```

## Requisitos Previos

- Docker y Docker Compose
- Kubernetes (minikube, kind, o cluster de producción)
- kubectl configurado
- Node.js 18+ (para desarrollo local)

## Desarrollo Local

### Configuración de Variables de Entorno

Cada servicio tiene su archivo de ejemplo de variables de entorno:

```bash
# Opción 1: Usar el script de configuración automática
# En Linux/Mac:
chmod +x setup.sh
./setup.sh

# En Windows:
setup.bat

# Opción 2: Configuración manual
cp frontend/env.example frontend/.env
cp api-gateway/env.example api-gateway/.env
cp auth-service/env.example auth-service/.env
cp product-service/env.example product-service/.env
```

**Importante**: Modifica los valores en los archivos `.env` según tu configuración local.

### Opción 1: Solo Base de Datos

```bash
# Levantar solo PostgreSQL
docker-compose -f docker-compose.dev.yml up -d

# Instalar dependencias y ejecutar servicios localmente
cd auth-service
npm install
npm run prisma:migrate
npm run start:dev

cd ../product-service
npm install
npm run prisma:migrate
npm run start:dev

cd ../api-gateway
npm install
npm run start:dev

cd ../frontend
npm install
npm run dev
```

### Opción 2: Todo con Docker

```bash
# Construir y levantar todos los servicios
docker-compose up --build
```

## Despliegue en Kubernetes

### Opción 1: Usando k3d (Recomendado - Más Rápido)

k3d es más ligero y rápido que Minikube, perfecto para desarrollo local.

#### Método Rápido (Scripts Automatizados)

```bash
# Linux/Mac
chmod +x check-requirements-k3d.sh deploy-k3d.sh cleanup-k3d.sh
./check-requirements-k3d.sh    # Verificar requisitos
./deploy-k3d.sh               # Desplegar automáticamente

# Windows
check-requirements-k3d.bat    # Verificar requisitos
deploy-k3d.bat               # Desplegar automáticamente
```

#### Método Manual con k3d

```bash
# 1. Instalar k3d
# Linux/macOS:
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
# Windows: choco install k3d

# 2. Crear cluster k3d
k3d cluster create productos-cluster --port "3000:3000@loadbalancer" --port "3001:3001@loadbalancer"

# 3. Construir imágenes
docker build -t frontend:latest ./frontend
docker build -t api-gateway:latest ./api-gateway
docker build -t auth-service:latest ./auth-service
docker build -t product-service:latest ./product-service

# 4. Importar imágenes a k3d
k3d image import frontend:latest -c productos-cluster
k3d image import api-gateway:latest -c productos-cluster
k3d image import auth-service:latest -c productos-cluster
k3d image import product-service:latest -c productos-cluster

# 5. Desplegar
kubectl apply -f k8s-manifests/

# 6. Acceder directamente (sin port-forwarding)
# Frontend: http://localhost:3000
# API Gateway: http://localhost:3001
```

### Opción 2: Usando Minikube (Tradicional)

#### Método Rápido (Scripts Automatizados)

```bash
# Linux/Mac
chmod +x check-requirements.sh deploy-k8s.sh cleanup-k8s.sh
./check-requirements.sh    # Verificar requisitos
./deploy-k8s.sh           # Desplegar automáticamente

# Windows
check-requirements.bat    # Verificar requisitos
deploy-k8s.bat           # Desplegar automáticamente
```

### Método Manual (Pasos Detallados)

#### 1. Preparación del Entorno

```bash
# Verificar herramientas
kubectl version --client
docker --version
minikube version  # Si usas minikube

# Configurar cluster
minikube start
# O usar kind: kind create cluster --name productos-cluster
# O activar Kubernetes en Docker Desktop
```

#### 2. Construir Imágenes Docker

```bash
# Construir todas las imágenes
docker build -t frontend:latest ./frontend
docker build -t api-gateway:latest ./api-gateway
docker build -t auth-service:latest ./auth-service
docker build -t product-service:latest ./product-service

# Cargar en minikube (si usas minikube)
minikube image load frontend:latest
minikube image load api-gateway:latest
minikube image load auth-service:latest
minikube image load product-service:latest
```

#### 3. Configurar Variables de Entorno

```bash
# Copiar archivos de producción
cp frontend/env.production frontend/.env
cp api-gateway/env.production api-gateway/.env
cp auth-service/env.production auth-service/.env
cp product-service/env.production product-service/.env
```

#### 4. Desplegar en Kubernetes

```bash
# Crear namespace
kubectl apply -f k8s-manifests/namespace.yaml

# Desplegar PostgreSQL
kubectl apply -f k8s-manifests/postgres.yaml
kubectl wait --for=condition=ready pod -l app=postgres -n productos-app --timeout=300s

# Desplegar servicios
kubectl apply -f k8s-manifests/auth-service.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/api-gateway.yaml
kubectl apply -f k8s-manifests/frontend.yaml

# Desplegar Ingress (opcional)
kubectl apply -f k8s-manifests/ingress.yaml
```

#### 5. Acceder a la Aplicación

```bash
# Port forwarding
kubectl port-forward -n productos-app service/frontend 3000:3000
kubectl port-forward -n productos-app service/api-gateway 3001:3001

# Acceder a http://localhost:3000
```

### Limpieza del Despliegue

#### Con k3d (Recomendado)

```bash
# Linux/Mac
chmod +x cleanup-k3d.sh
./cleanup-k3d.sh

# Windows
cleanup-k3d.bat

# O manualmente
k3d cluster delete productos-cluster
```

#### Con Minikube

```bash
# Linux/Mac
chmod +x cleanup-k8s.sh
./cleanup-k8s.sh

# Windows
cleanup-k8s.bat

# O manualmente
kubectl delete namespace productos-app
```

### Comparación: k3d vs Minikube

| Característica       | k3d                  | Minikube                    |
| -------------------- | -------------------- | --------------------------- |
| **Velocidad**        | ⚡ Muy rápido (~10s) | 🐌 Más lento (~1-2min)      |
| **Recursos**         | 💚 Muy bajos         | 🟡 Moderados                |
| **Acceso**           | 🔗 Directo a puertos | 🔄 Requiere port-forwarding |
| **Complejidad**      | 💚 Simple            | 🟡 Media                    |
| **Compatibilidad**   | 🟡 Buena             | ✅ Excelente                |
| **Recomendado para** | 🚀 Desarrollo rápido | 🏢 Aprendizaje completo     |

## Endpoints de la API

### Autenticación

- `POST /auth/login` - Iniciar sesión
- `POST /auth/register` - Registrarse

### Productos

- `GET /products` - Listar productos
- `GET /products/:id` - Obtener producto
- `POST /products` - Crear producto
- `PUT /products/:id` - Actualizar producto
- `DELETE /products/:id` - Eliminar producto

## Variables de Entorno

### Frontend

- `VITE_API_BASE_URL` - URL base de la API Gateway
- `VITE_APP_TITLE` - Título de la aplicación
- `VITE_APP_VERSION` - Versión de la aplicación

### Auth Service

- `DATABASE_URL` - URL de conexión a PostgreSQL
- `JWT_SECRET` - Clave secreta para JWT (cambiar en producción)
- `JWT_EXPIRES_IN` - Tiempo de expiración del JWT
- `PORT` - Puerto del servicio (por defecto: 3002)
- `NODE_ENV` - Entorno de ejecución

### Product Service

- `DATABASE_URL` - URL de conexión a PostgreSQL
- `PORT` - Puerto del servicio (por defecto: 3003)
- `NODE_ENV` - Entorno de ejecución

### API Gateway

- `AUTH_SERVICE_URL` - URL del servicio de autenticación
- `PRODUCT_SERVICE_URL` - URL del servicio de productos
- `PORT` - Puerto del servicio (por defecto: 3001)
- `NODE_ENV` - Entorno de ejecución

### Archivos de Configuración

- `env.example` - Variables de ejemplo para desarrollo
- `env.production` - Variables para producción
- `.env` - Variables locales (no versionar)

## Comandos Útiles

```bash
# Ver logs de un servicio
kubectl logs -f deployment/auth-service -n productos-app

# Escalar un servicio
kubectl scale deployment auth-service --replicas=3 -n productos-app

# Ver todos los pods
kubectl get pods -n productos-app

# Ver servicios
kubectl get services -n productos-app

# Eliminar todo el namespace
kubectl delete namespace productos-app
```

## Desarrollo

### Estructura de Base de Datos

#### Tabla Users (Auth Service)

- id (String, PK)
- email (String, Unique)
- name (String)
- password (String, hashed)
- createdAt (DateTime)
- updatedAt (DateTime)

#### Tabla Products (Product Service)

- id (String, PK)
- name (String)
- description (String)
- price (Float)
- stock (Int)
- createdAt (DateTime)
- updatedAt (DateTime)

### Migraciones de Prisma

```bash
# En cada servicio que usa Prisma
cd auth-service
npx prisma migrate dev --name init

cd ../product-service
npx prisma migrate dev --name init
```

## Troubleshooting

1. **Error de conexión a base de datos**: Verificar que PostgreSQL esté ejecutándose y las variables de entorno sean correctas.

2. **Error de CORS**: Verificar que las URLs de origen estén configuradas correctamente en cada servicio.

3. **Error de JWT**: Verificar que `JWT_SECRET` esté configurado en el Auth Service.

4. **Pods en estado Pending**: Verificar recursos disponibles en el cluster y límites de CPU/memoria.

## Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request
