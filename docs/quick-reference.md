# Quick Reference - Despliegue Hetzner

Resumen rápido de comandos para despliegue en Hetzner.

## 📋 Flujo Rápido (TL;DR)

### [Windows local - PowerShell]

```powershell
# Preparar código
git add .
git commit -m "Cambios"
git push origin main
```

### [Servidor Hetzner - SSH]

```bash
# 1. Primera vez - Setup inicial (≈ 15-20 min)
cd /opt/career-copilot
git clone https://github.com/tuusuario/career-copilot.git .
nano .env.prod  # Editar variables
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

# 2. Verificar
docker compose -f infra/docker-compose.prod.yml ps
curl http://localhost:8000/health

# 3. Futuras actualizaciones (≈ 5 min)
git pull origin main
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

---

## 🔧 Comandos Útiles

```bash
# Status
docker compose -f infra/docker-compose.prod.yml ps

# Logs (tiempo real)
docker compose -f infra/docker-compose.prod.yml logs -f

# Logs específicos
docker compose -f infra/docker-compose.prod.yml logs -f api
docker compose -f infra/docker-compose.prod.yml logs -f web

# Entrar a contenedor
docker compose -f infra/docker-compose.prod.yml exec api bash
docker compose -f infra/docker-compose.prod.yml exec web sh

# Entrar a PostgreSQL
docker compose -f infra/docker-compose.prod.yml exec postgres psql -U postgres -d career_copilot

# Reiniciar servicio
docker compose -f infra/docker-compose.prod.yml restart api

# Detener todo
docker compose -f infra/docker-compose.prod.yml down

# Iniciar todo
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

---

## 🚨 Troubleshooting Rápido

| Problema | Solución |
|----------|----------|
| Contenedor no inicia | `docker compose -f infra/docker-compose.prod.yml logs api` |
| Puerto en uso | Cambiar `API_PORT=8001` en `.env.prod` |
| SSH lento | Usar `-o ConnectTimeout=5` |
| Disk full | `docker system prune -a` |
| DB corrupta | `docker volume rm career-copilot_postgres_data` + `up -d` |

---

## 📍 Ubicaciones Clave

```
Hetzner - /opt/career-copilot/
├── .env.prod                    # Variables (editar en nano)
├── infra/
│   └── docker-compose.prod.yml
├── apps/
│   ├── api/                     # Puerto 8000
│   └── web/                     # Puerto 3000
└── docs/
    ├── deploy-hetzner.md        # Guía completa
    └── quick-reference.md       # Este archivo
```

---

## 🔐 Variables Críticas en .env.prod

```env
POSTGRES_PASSWORD=cambiar_esto_123
REDIS_PASSWORD=cambiar_esto_456
CORS_ORIGINS=https://tudominio.com
NEXT_PUBLIC_API_URL=https://api.tudominio.com
SECRET_KEY=openssl rand -hex 32
API_KEY=openssl rand -hex 32
```

---

## ✅ Checklist de Despliegue

- [ ] Dominio apunta a IP de Hetzner
- [ ] Docker instalado (`docker --version`)
- [ ] Git clone completado
- [ ] `.env.prod` editado con valores reales
- [ ] Firewall UFW configurado (puertos 80, 443, 22)
- [ ] `docker compose build` sin errores
- [ ] `docker compose up -d` sin errores
- [ ] `curl http://localhost:8000/health` → 200 OK
- [ ] Nginx/reverse proxy configurado
- [ ] SSL certificate instalado (Let's Encrypt)
- [ ] Acceso público desde navegador funciona

---

**Para guía completa, ver:** [docs/deploy-hetzner.md](deploy-hetzner.md)
