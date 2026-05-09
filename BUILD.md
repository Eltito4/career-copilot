# Comandos para Construir y Validar con Docker

## Requisitos Previos
```bash
# Instalar Docker Desktop
# https://www.docker.com/products/docker-desktop

# Verificar instalación
docker --version
docker compose version
```

## Construcción Local

### 1. Crear archivo .env.prod
```bash
# Desde la raíz del proyecto
cp .env.prod.example .env.prod

# Editar .env.prod con valores para desarrollo local (opcional)
```

### 2. Construir las imágenes Docker
```bash
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build
```

**Salida esperada:**
```
[+] Building 45.2s (25/25) FINISHED
 => [postgres internal] load build definition
 => [api internal] load build definition
 => [web internal] load build definition
 ...
 => exporting to image
 => => naming to career-copilot-api:latest
 => => naming to career-copilot-web:latest
```

### 3. Iniciar servicios
```bash
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

### 4. Verificar estado
```bash
docker compose -f infra/docker-compose.prod.yml ps
```

**Salida esperada:**
```
NAME                      COMMAND                  SERVICE   STATUS      PORTS
career-copilot-api       "uvicorn main:app ..."   api       Up 10s      0.0.0.0:8000->8000/tcp
career-copilot-postgres  "postgres"               postgres  Up 15s      0.0.0.0:5432->5432/tcp
career-copilot-redis     "redis-server ..."       redis     Up 12s      0.0.0.0:6379->6379/tcp
career-copilot-web       "node server.js"         web       Up 5s       0.0.0.0:3000->3000/tcp
```

### 5. Probar endpoints
```bash
# API
curl http://localhost:8000/
curl http://localhost:8000/health
curl http://localhost:8000/api/profiles

# Web
curl http://localhost:3000/
```

### 6. Ver logs
```bash
# Todos los servicios
docker compose -f infra/docker-compose.prod.yml logs -f

# Solo API
docker compose -f infra/docker-compose.prod.yml logs -f api

# Solo web
docker compose -f infra/docker-compose.prod.yml logs -f web
```

### 7. Detener servicios
```bash
docker compose -f infra/docker-compose.prod.yml down
```

### 8. Detener y eliminar volúmenes (limpiar todo)
```bash
docker compose -f infra/docker-compose.prod.yml down -v
```

## Solución de Problemas

### Error: "docker: command not found"
→ Instala Docker Desktop desde https://www.docker.com/products/docker-desktop

### Error: Port 8000 already in use
```bash
# Cambiar puerto en .env.prod
API_PORT=8001
```

### Error: Port 3000 already in use
```bash
# Cambiar puerto en .env.prod
WEB_PORT=3001
```

### Error: Permission denied
```bash
# En Linux/Mac, ejecutar con sudo
sudo docker compose ...
```

### Contenedor falla al iniciar
```bash
# Ver logs detallados
docker compose -f infra/docker-compose.prod.yml logs api
docker compose -f infra/docker-compose.prod.yml logs web
```

## Desarrollo Local (sin Docker)

Si prefieres ejecutar directamente sin Docker:

### Backend
```bash
cd apps/api
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```

### Frontend
```bash
cd apps/web
npm install
npm run dev
```
