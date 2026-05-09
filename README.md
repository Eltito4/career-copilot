# Career Copilot - Docker Deployment

Proyecto preparado para despliegue en Hetzner con Docker y Docker Compose.

## Estructura del Proyecto

```
career-copilot/
├── apps/
│   ├── api/                 # Backend FastAPI
│   │   ├── main.py
│   │   ├── requirements.txt
│   │   ├── Dockerfile
│   │   └── .dockerignore
│   └── web/                 # Frontend Next.js
│       ├── package.json
│       ├── next.config.js
│       ├── Dockerfile
│       └── .dockerignore
├── infra/
│   └── docker-compose.prod.yml
├── .env.prod.example        # Variables de entorno de ejemplo
└── README.md
```

## Configuración y Despliegue

### 1. Preparar Archivo de Entorno

```bash
cp .env.prod.example .env.prod
# Editar .env.prod con tus valores reales
```

### 2. Construir Imágenes Docker

```bash
docker-compose -f infra/docker-compose.prod.yml build
```

### 3. Iniciar Servicios

```bash
docker-compose -f infra/docker-compose.prod.yml up -d
```

### 4. Verificar Estado

```bash
docker-compose -f infra/docker-compose.prod.yml ps
```

## Servicios Incluidos

- **PostgreSQL 16** con pgvector para embeddings
- **Redis 7** para caché y sesiones
- **FastAPI** en puerto 8000
- **Next.js** en puerto 3000

## Notas de Seguridad

- ⚠️ Cambiar todas las contraseñas en `.env.prod` antes de producción
- Usar variables de entorno seguras en Hetzner
- Configurar CORS_ORIGINS con tu dominio actual
- Usar HTTPS en producción
