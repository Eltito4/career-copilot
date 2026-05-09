# 📚 Documentación Completa - Career Copilot

## 📁 Estructura de Archivos Creados

```
career-copilot/
├── apps/
│   ├── api/
│   │   ├── .dockerignore
│   │   ├── .env.example               # Variables de desarrollo
│   │   ├── Dockerfile                 # Imagen Python 3.11
│   │   ├── main.py                    # FastAPI con CORS configurable
│   │   └── requirements.txt           # Dependencias Python
│   │
│   └── web/
│       ├── .dockerignore
│       ├── .env.example               # Variables de desarrollo
│       ├── Dockerfile                 # Node 22 Alpine, multi-stage
│       ├── next.config.js             # Next.js 14 standalone
│       └── package.json               # Dependencias Node
│
├── docs/
│   ├── README.md                      # Índice de documentación
│   ├── deploy-hetzner.md              # Guía paso a paso completa
│   ├── nginx-config.md                # Configuración Nginx/SSL
│   └── quick-reference.md             # Referencia rápida de comandos
│
├── infra/
│   └── docker-compose.prod.yml        # PostgreSQL, Redis, API, Web
│
├── .env.prod                          # Variables producción (generado)
├── .env.prod.example                  # Plantilla de variables
├── .gitignore                         # Git ignore
├── BUILD.md                           # Construcción local
├── install.sh                         # Script instalación Hetzner
├── update.sh                          # Script actualización código
└── README.md                          # Visión general proyecto
```

---

## 🎯 Archivos por Propósito

### 📖 Documentación Principal

| Archivo | Propósito | Tamaño | Tiempo |
|---------|-----------|--------|--------|
| [docs/deploy-hetzner.md](docs/deploy-hetzner.md) | Guía completa paso a paso | 📄 Grande | 30-40 min |
| [docs/quick-reference.md](docs/quick-reference.md) | Comandos rápidos y checklist | 📄 Pequeño | 5 min |
| [docs/nginx-config.md](docs/nginx-config.md) | Nginx y SSL con Let's Encrypt | 📄 Mediano | 15 min |
| [docs/README.md](docs/README.md) | Índice de toda la documentación | 📄 Mediano | 10 min |
| [BUILD.md](BUILD.md) | Construcción y testing local | 📄 Pequeño | 10 min |
| [README.md](README.md) | Visión general proyecto | 📄 Pequeño | 5 min |

---

### 🔧 Scripts Automatizados

| Script | Propósito | Comando |
|--------|-----------|---------|
| [install.sh](install.sh) | Instalación completa en Hetzner | `bash install.sh <repo-url>` |
| [update.sh](update.sh) | Actualizar código y reiniciar | `bash update.sh` |

---

### 🐳 Configuración Docker

| Archivo | Propósito |
|---------|-----------|
| [infra/docker-compose.prod.yml](infra/docker-compose.prod.yml) | Orquestación de servicios (postgres, redis, api, web) |
| [apps/api/Dockerfile](apps/api/Dockerfile) | Imagen FastAPI/Python 3.11 |
| [apps/api/requirements.txt](apps/api/requirements.txt) | Dependencias Python (FastAPI, SQLAlchemy, etc) |
| [apps/api/.dockerignore](apps/api/.dockerignore) | Archivos a excluir en imagen |
| [apps/web/Dockerfile](apps/web/Dockerfile) | Imagen Next.js Node 22 Alpine |
| [apps/web/package.json](apps/web/package.json) | Dependencias Node (React, Next.js) |
| [apps/web/.dockerignore](apps/web/.dockerignore) | Archivos a excluir en imagen |

---

### ⚙️ Configuración de Aplicaciones

| Archivo | Propósito |
|---------|-----------|
| [apps/api/main.py](apps/api/main.py) | Backend FastAPI con CORS desde env |
| [apps/api/.env.example](apps/api/.env.example) | Variables de desarrollo API |
| [apps/web/next.config.js](apps/web/next.config.js) | Config Next.js (standalone output) |
| [apps/web/.env.example](apps/web/.env.example) | Variables de desarrollo Web |
| [.env.prod.example](.env.prod.example) | Plantilla producción (todos los servicios) |
| [.env.prod](.env.prod) | Valores producción (generado) |

---

### 📝 Otros Archivos

| Archivo | Propósito |
|---------|-----------|
| [.gitignore](.gitignore) | Archivos ignorados por Git |

---

## 🚀 Guía de Inicio Rápido

### Para Instalar en Hetzner (Automatizado)

```bash
# En Hetzner
bash install.sh https://github.com/tuusuario/career-copilot.git
```

Esto automáticamente:
- ✅ Actualiza sistema
- ✅ Instala Docker
- ✅ Configura UFW firewall
- ✅ Clona repositorio
- ✅ Crea .env.prod seguro
- ✅ Construye imágenes
- ✅ Inicia servicios

---

### Para Instalar en Hetzner (Manual)

1. Lee [docs/deploy-hetzner.md - Paso 1-9](docs/deploy-hetzner.md)
2. Ejecuta cada paso manualmente
3. Guarda [docs/quick-reference.md](docs/quick-reference.md)

---

### Para Desarrollar Localmente

1. Lee [BUILD.md](BUILD.md)
2. Construye: `docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build`
3. Ejecuta: `docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d`

---

### Para Actualizar Código en Hetzner

```bash
bash update.sh
```

---

## 📋 Comandos Principales

### Construcción

```bash
# Build (primero)
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

# Iniciar
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

# Detener
docker compose -f infra/docker-compose.prod.yml down
```

### Monitoreo

```bash
# Status
docker compose -f infra/docker-compose.prod.yml ps

# Logs
docker compose -f infra/docker-compose.prod.yml logs -f

# Logs API específicamente
docker compose -f infra/docker-compose.prod.yml logs -f api
```

### Acceso

```bash
# Entrar a API
docker compose -f infra/docker-compose.prod.yml exec api bash

# Entrar a Web
docker compose -f infra/docker-compose.prod.yml exec web sh

# Entrar a PostgreSQL
docker compose -f infra/docker-compose.prod.yml exec postgres psql -U postgres -d career_copilot
```

### Actualización

```bash
# Descargar cambios
git pull origin main

# Reconstruir
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

# Reiniciar
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

---

## 🔐 Seguridad - Cambios Críticos

⚠️ **ANTES DE DESPLEGAR EN PRODUCCIÓN**, cambiar en `.env.prod`:

```env
# 1. Contraseña PostgreSQL
POSTGRES_PASSWORD=cambiar_esto_123

# 2. Contraseña Redis
REDIS_PASSWORD=cambiar_esto_456

# 3. Dominio actual
CORS_ORIGINS=https://tudominio.com,https://www.tudominio.com
NEXT_PUBLIC_API_URL=https://api.tudominio.com

# 4. Claves secretas
SECRET_KEY=openssl rand -hex 32
API_KEY=openssl rand -hex 32

# 5. Deshabilitar debug
DEBUG=false
```

---

## ✅ Verificación Post-Instalación

```bash
# Health check API
curl http://localhost:8000/health
# Esperado: {"status":"healthy"}

# Health check Web
curl http://localhost:3000/
# Esperado: código HTML

# Ver todos los servicios
docker compose -f infra/docker-compose.prod.yml ps
# Esperado: todos "Up" y "healthy"
```

---

## 📊 Servicios Incluidos

| Servicio | Imagen | Puerto | URL Interna |
|----------|--------|--------|-------------|
| API | Python 3.11 | 8000 | http://api:8000 |
| Web | Node 22 Alpine | 3000 | http://web:3000 |
| PostgreSQL | pgvector:pg16 | 5432 | postgres:5432 |
| Redis | redis:7-alpine | 6379 | redis:6379 |

---

## 🔗 Variables de Entorno Principales

### [.env.prod](.env.prod)

```env
# Base de datos
POSTGRES_DB=career_copilot
POSTGRES_USER=postgres
POSTGRES_PASSWORD=***

# Redis
REDIS_PASSWORD=***

# API
API_PORT=8000
CORS_ORIGINS=https://tudominio.com
DATABASE_URL=postgresql://...
REDIS_URL=redis://...

# Web
WEB_PORT=3000
NEXT_PUBLIC_API_URL=https://api.tudominio.com
NODE_ENV=production
```

---

## 🆘 Troubleshooting Rápido

| Problema | Solución |
|----------|----------|
| Contenedor no inicia | `docker compose logs api` |
| Puerto en uso | Cambiar `*_PORT` en `.env.prod` |
| Base de datos conecta error | Verificar `DATABASE_URL` en `.env.prod` |
| API no responde | `curl http://localhost:8000/health` |
| Disco lleno | `docker system prune -a` |

Ver más en [docs/quick-reference.md#-troubleshooting-rápido](docs/quick-reference.md#--troubleshooting-rápido)

---

## 📞 Flujo de Soporte

### Problema en instalación inicial
→ Lee [docs/deploy-hetzner.md](docs/deploy-hetzner.md)

### Comando rápido
→ Abre [docs/quick-reference.md](docs/quick-reference.md)

### Necesitas HTTPS/SSL
→ Sigue [docs/nginx-config.md](docs/nginx-config.md)

### Necesitas desarrollo local
→ Abre [BUILD.md](BUILD.md)

### Algo específico no funciona
→ Ver [docs/deploy-hetzner.md#paso-14-troubleshooting](docs/deploy-hetzner.md#paso-14-troubleshooting)

---

## 📈 Actualización Futura

Cada vez que hagas cambios:

```bash
# Localmente
git push origin main

# En Hetzner
bash update.sh
```

El script automatiza todo: pull, build, restart, verify.

---

**Documentación Completa | Última actualización: Mayo 2026 | Versión: 1.0.0**

¿Preguntas? Revisa [docs/README.md](docs/README.md) para el índice completo.
