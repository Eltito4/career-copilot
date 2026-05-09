# Guía de Despliegue: Career Copilot en Hetzner

Esta guía proporciona instrucciones paso a paso para desplegar Career Copilot en un servidor Hetzner usando Docker.

## Requisitos Previos

- **Servidor Hetzner** con Ubuntu 22.04 LTS o superior
- **Dominio** apuntando a la IP del servidor (opcional)
- **SSH** acceso al servidor
- **Git** instalado en Hetzner

---

## Paso 1: Preparación en Máquina Local

### [Windows local - PowerShell]

Antes de desplegar, asegúrate de tener los archivos preparados en tu máquina local:

```powershell
# Navegar al directorio del proyecto
cd $env:USERPROFILE\OneDrive\Escritorio\career-copilot

# Verificar estructura
dir

# Verificar que existen los archivos críticos
if (Test-Path ".env.prod.example") { Write-Host "✓ .env.prod.example existe" }
if (Test-Path "infra/docker-compose.prod.yml") { Write-Host "✓ docker-compose.prod.yml existe" }
if (Test-Path "apps/api/Dockerfile") { Write-Host "✓ Dockerfile API existe" }
if (Test-Path "apps/web/Dockerfile") { Write-Host "✓ Dockerfile Web existe" }
```

Asegúrate de que el repositorio está en Git:

```powershell
# Inicializar git (si no lo está)
git init

# Añadir todos los archivos
git add .

# Crear commit inicial
git commit -m "Initial commit: Career Copilot con Docker"

# Añadir repositorio remoto (reemplaza con tu URL de GitHub/GitLab)
# git remote add origin https://github.com/tuusuario/career-copilot.git
# git push -u origin main
```

---

## Paso 2: Acceso al Servidor Hetzner

### [Windows local - PowerShell]

Conectar al servidor SSH:

```powershell
# Reemplazar con la IP o dominio de tu servidor
$SSH_USER = "root"
$SSH_HOST = "tuservidor.example.com"  # o dirección IP

# Conectar
ssh $SSH_USER@$SSH_HOST

# Primera vez (aceptar fingerprint)
# ¿Estás seguro de que deseas continuar conectando (yes/no)?
# Escribir: yes
```

---

## Paso 3: Preparación del Servidor Hetzner

### [Servidor Hetzner - SSH - /root]

Una vez conectado al servidor, ejecutar estos comandos:

#### 3.1 Actualizar el sistema

```bash
apt update && apt upgrade -y
```

**Salida esperada:**
```
Reading package lists... Done
Building dependency tree... Done
...
0 upgraded, 0 newly installed, 0 removed
```

#### 3.2 Instalar dependencias básicas

```bash
apt install -y curl wget git vim htop
```

#### 3.3 Instalar Docker

```bash
# Descargar script oficial de instalación
curl -fsSL https://get.docker.com -o get-docker.sh

# Ejecutar script
sudo sh get-docker.sh

# Limpiar
rm get-docker.sh
```

**Verificar instalación:**

```bash
docker --version
docker compose version
```

**Salida esperada:**
```
Docker version 24.0.0, build abcdef1
Docker Compose version 2.23.0
```

#### 3.4 Dar permisos a usuario (opcional, recomendado)

```bash
# Si quieres usar docker sin sudo
usermod -aG docker $USER

# Aplicar cambios del grupo
newgrp docker

# Verificar
docker ps
```

---

## Paso 4: Configurar Firewall UFW

### [Servidor Hetzner - SSH]

#### 4.1 Habilitar UFW

```bash
ufw enable
```

**Confirmar:**
```
Command may disrupt existing ssh connections. Proceed with operation (y|n)? y
Firewall is active and enabled on system startup
```

#### 4.2 Permitir SSH

```bash
ufw allow 22/tcp
```

#### 4.3 Permitir HTTP y HTTPS

```bash
ufw allow 80/tcp
ufw allow 443/tcp
```

#### 4.4 Permitir puertos de aplicación (opcional para debug)

```bash
# API (solo si necesitas acceso externo)
# ufw allow 8000/tcp

# Web (solo si necesitas acceso externo)
# ufw allow 3000/tcp

# Database (NUNCA expongas a público)
# ufw allow 5432/tcp

# Redis (NUNCA expongas a público)
# ufw allow 6379/tcp
```

#### 4.5 Verificar configuración

```bash
ufw status verbose
```

**Salida esperada:**
```
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
443/tcp                    ALLOW       Anywhere
22/tcp (v6)                ALLOW       Anywhere (v6)
80/tcp (v6)                ALLOW       Anywhere (v6)
443/tcp (v6)               ALLOW       Anywhere (v6)
```

---

## Paso 5: Clonar Repositorio

### [Servidor Hetzner - SSH - /root]

#### 5.1 Crear directorio de aplicación

```bash
# Crear carpeta
mkdir -p /opt/career-copilot

# Cambiar propietario (si usaste usuario no-root)
# chown -R $USER:$USER /opt/career-copilot

# Navegar
cd /opt/career-copilot
```

#### 5.2 Clonar repositorio

```bash
# Si está en GitHub (reemplaza URL)
git clone https://github.com/tuusuario/career-copilot.git .

# O si usas SSH (requiere configuración previa)
# git clone git@github.com:tuusuario/career-copilot.git .

# Si aún no está en Git, copiar manualmente desde local
# scp -r C:\ruta\local\career-copilot root@tuservidor:/opt/
```

#### 5.3 Verificar estructura

```bash
ls -la

# Debería mostrar:
# drwxr-xr-x  apps
# drwxr-xr-x  infra
# drwxr-xr-x  docs
# -rw-r--r--  .env.prod.example
# -rw-r--r--  .gitignore
# -rw-r--r--  docker-compose.prod.yml
# -rw-r--r--  README.md
```

---

## Paso 6: Configurar Variables de Entorno

### [Servidor Hetzner - nano - /opt/career-copilot]

#### 6.1 Crear archivo .env.prod

```bash
nano .env.prod
```

#### 6.2 Copiar y editar contenido

Pega el siguiente contenido (reemplaza valores):

```env
# ===========================
# PostgreSQL Configuration
# ===========================
POSTGRES_DB=career_copilot
POSTGRES_USER=postgres
POSTGRES_PASSWORD=tu_contraseña_postgres_fuerte_aqui_123_cambiar
POSTGRES_PORT=5432

# ===========================
# Redis Configuration
# ===========================
REDIS_PASSWORD=tu_contraseña_redis_fuerte_aqui_123_cambiar
REDIS_PORT=6379

# ===========================
# API Configuration
# ===========================
API_PORT=8000
DATABASE_URL=postgresql://postgres:tu_contraseña_postgres_fuerte_aqui_123_cambiar@postgres:5432/career_copilot
REDIS_URL=redis://:tu_contraseña_redis_fuerte_aqui_123_cambiar@redis:6379/0
CORS_ORIGINS=https://tudominio.com,https://www.tudominio.com
DEBUG=false
ENVIRONMENT=production

# ===========================
# Web Configuration
# ===========================
WEB_PORT=3000
NEXT_PUBLIC_API_URL=https://api.tudominio.com
NODE_ENV=production

# ===========================
# Security (CAMBIAR VALORES)
# ===========================
SECRET_KEY=genera_una_clave_segura_aqui_con_openssl_rand
API_KEY=genera_una_api_key_segura_aqui_con_openssl_rand
```

#### 6.3 Instrucciones para guardar en nano

1. Presionar `Ctrl + O` (Write Out)
2. Presionar `Enter` para confirmar el nombre
3. Presionar `Ctrl + X` (Exit)

#### 6.4 Generar contraseñas seguras (opcional)

Si necesitas generar contraseñas seguras:

```bash
# Generar contraseña de 32 caracteres
openssl rand -base64 32

# Generar SECRET_KEY
openssl rand -hex 32

# Ejemplo de salida:
# aBc123XyZ+DEf456GhIjKlMnOpQrStUvWxYz==
```

---

## Paso 7: Construir Imágenes Docker

### [Servidor Hetzner - SSH - /opt/career-copilot]

#### 7.1 Construir imágenes (ADVERTENCIA: Toma 5-10 minutos)

```bash
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build
```

**Salida esperada:**
```
[+] Building 240.5s (25/25) FINISHED
 => [postgres internal] pull alpine:latest
 => [postgres] Pulling from library/postgres
 => [api stage-0 1/7] FROM python:3.11-slim
 => [api stage-0 2/7] WORKDIR /app
 ...
 => exporting to image
 => => naming to career-copilot-api:latest
 => => naming to career-copilot-web:latest
```

⏳ **Esto puede tardar varios minutos. Espera pacientemente.**

#### 7.2 Verificar imágenes creadas

```bash
docker images | grep career-copilot
```

**Salida esperada:**
```
career-copilot-api    latest    abc123def456    2 minutes ago    500MB
career-copilot-web    latest    xyz789uvw012    2 minutes ago    450MB
```

---

## Paso 8: Iniciar Servicios

### [Servidor Hetzner - SSH - /opt/career-copilot]

#### 8.1 Iniciar todos los servicios

```bash
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

**Salida esperada:**
```
[+] Running 5/5
 ✔ Network career-copilot-network  Created
 ✔ Container career-copilot-postgres  Started
 ✔ Container career-copilot-redis     Started
 ✔ Container career-copilot-api       Started
 ✔ Container career-copilot-web       Started
```

#### 8.2 Verificar que todos los servicios estén corriendo

```bash
docker compose -f infra/docker-compose.prod.yml ps
```

**Salida esperada:**
```
NAME                      COMMAND                  SERVICE     STATUS
career-copilot-api       "uvicorn main:app ..."   api         Up 15s (healthy)
career-copilot-postgres  "postgres"               postgres    Up 20s (healthy)
career-copilot-redis     "redis-server ..."       redis       Up 18s (healthy)
career-copilot-web       "node server.js"         web         Up 5s (starting)
```

---

## Paso 9: Verificar Funcionamiento

### [Servidor Hetzner - SSH - /opt/career-copilot]

#### 9.1 Probar API

```bash
# Health check
curl http://localhost:8000/health

# Salida esperada:
# {"status":"healthy"}

# Endpoint raíz
curl http://localhost:8000/

# Salida esperada:
# {"message":"Career Copilot API","version":"1.0.0"}
```

#### 9.2 Probar Web

```bash
# Verificar que el servidor web responde
curl -I http://localhost:3000/

# Salida esperada:
# HTTP/1.1 200 OK
# Content-Type: text/html; charset=utf-8
```

#### 9.3 Ver logs detallados

```bash
# Todos los servicios
docker compose -f infra/docker-compose.prod.yml logs -f

# Solo API
docker compose -f infra/docker-compose.prod.yml logs -f api

# Solo Web
docker compose -f infra/docker-compose.prod.yml logs -f web

# Solo PostgreSQL
docker compose -f infra/docker-compose.prod.yml logs -f postgres

# Solo Redis
docker compose -f infra/docker-compose.prod.yml logs -f redis

# Presionar Ctrl+C para salir
```

---

## Paso 10: Configurar Nginx como Reverse Proxy (Recomendado)

### [Servidor Hetzner - SSH - /root]

Para exponer la aplicación públicamente con HTTPS, instalar y configurar Nginx:

#### 10.1 Instalar Nginx

```bash
apt install -y nginx
```

#### 10.2 Crear configuración

```bash
nano /etc/nginx/sites-available/career-copilot
```

#### 10.3 Pegar configuración

```nginx
upstream api {
    server localhost:8000;
}

upstream web {
    server localhost:3000;
}

server {
    listen 80;
    server_name tudominio.com www.tudominio.com;
    
    # Redirigir HTTP a HTTPS (después de configurar SSL)
    # return 301 https://$server_name$request_uri;

    # API
    location /api/ {
        proxy_pass http://api;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Web
    location / {
        proxy_pass http://web;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

#### 10.4 Habilitar configuración

```bash
ln -s /etc/nginx/sites-available/career-copilot /etc/nginx/sites-enabled/

# Eliminar configuración por defecto (opcional)
rm /etc/nginx/sites-enabled/default
```

#### 10.5 Probar y recargar Nginx

```bash
nginx -t

# Debería mostrar:
# nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
# nginx: configuration file /etc/nginx/nginx.conf test is successful

# Recargar
systemctl reload nginx
```

#### 10.6 Instalar SSL (Let's Encrypt)

```bash
apt install -y certbot python3-certbot-nginx

# Generar certificado (reemplazar dominio)
certbot --nginx -d tudominio.com -d www.tudominio.com

# Seguir instrucciones interactivas
# Proporcionar email
# Aceptar términos (A)
```

---

## Paso 11: Monitoreo y Mantenimiento

### [Servidor Hetzner - SSH - /opt/career-copilot]

#### 11.1 Ver estado de servicios

```bash
# Estado actual
docker compose -f infra/docker-compose.prod.yml ps

# Estad estadísticas de uso
docker stats
```

#### 11.2 Ver logs en tiempo real

```bash
# Todos los servicios
docker compose -f infra/docker-compose.prod.yml logs -f --tail 100

# Especificación más reciente
docker compose -f infra/docker-compose.prod.yml logs -f api --tail 50
```

#### 11.3 Ejecutar comandos dentro de contenedores

```bash
# Acceder a la API
docker compose -f infra/docker-compose.prod.yml exec api bash

# Acceder a la Web
docker compose -f infra/docker-compose.prod.yml exec web sh

# Acceder a PostgreSQL
docker compose -f infra/docker-compose.prod.yml exec postgres psql -U postgres -d career_copilot
```

---

## Paso 12: Actualización Futura del Código

### [Windows local - PowerShell]

Cuando tengas nuevos cambios:

```powershell
# Hacer cambios en el código
# ...

# Hacer commit
git add .
git commit -m "Descripción de cambios"

# Push a repositorio remoto
git push origin main
```

### [Servidor Hetzner - SSH - /opt/career-copilot]

Actualizar en el servidor:

```bash
# Navegar al directorio
cd /opt/career-copilot

# Descargar cambios
git pull origin main

# Reconstruir imágenes
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

# Reiniciar servicios
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

# Verificar que todo sigue funcionando
docker compose -f infra/docker-compose.prod.yml ps

# Ver logs
docker compose -f infra/docker-compose.prod.yml logs -f
```

---

## Paso 13: Backup de Datos

### [Servidor Hetzner - SSH]

#### 13.1 Backup de PostgreSQL

```bash
# Crear directorio de backups
mkdir -p /opt/career-copilot/backups

# Hacer backup
docker compose -f infra/docker-compose.prod.yml exec postgres \
  pg_dump -U postgres -d career_copilot > \
  /opt/career-copilot/backups/career_copilot_$(date +%Y%m%d_%H%M%S).sql

# Listar backups
ls -lh /opt/career-copilot/backups/
```

#### 13.2 Backup de Redis

```bash
# Redis ya tiene persistencia habilitada en docker-compose.prod.yml
# Los datos se guardan en volúmenes de Docker

# Ver volúmenes
docker volume ls | grep career-copilot

# Inspeccionar volumen
docker volume inspect career-copilot_redis_data
```

#### 13.3 Backup automatizado (cron job)

```bash
# Abrir crontab
crontab -e

# Añadir esta línea para hacer backup diario a las 2 AM:
0 2 * * * cd /opt/career-copilot && docker compose -f infra/docker-compose.prod.yml exec postgres pg_dump -U postgres -d career_copilot > backups/career_copilot_$(date +\%Y\%m\%d).sql

# Guardar (Ctrl+O, Enter, Ctrl+X en nano)
```

---

## Paso 14: Troubleshooting

### [Servidor Hetzner - SSH]

#### Problema: Contenedor falla al iniciar

```bash
# Ver logs detallados
docker compose -f infra/docker-compose.prod.yml logs api

# Revisar que .env.prod existe
cat .env.prod

# Revisar permisos
ls -la .env.prod
```

#### Problema: Puerto ya en uso

```bash
# Ver qué proceso usa el puerto 8000
netstat -tuln | grep 8000

# Matar proceso (usar con cuidado)
kill -9 <PID>

# O cambiar puerto en .env.prod
nano .env.prod
# Cambiar: API_PORT=8001
```

#### Problema: Espacio en disco bajo

```bash
# Ver uso de disco
df -h

# Limpiar imágenes no usadas
docker image prune -a

# Limpiar volúmenes no usados
docker volume prune

# Limpiar todo (CUIDADO: perderás datos)
docker system prune -a
```

#### Problema: Base de datos corrupta

```bash
# Detener servicios
docker compose -f infra/docker-compose.prod.yml down

# Eliminar volúmenes (ESTO BORRA LOS DATOS)
docker volume rm career-copilot_postgres_data

# Reiniciar
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

---

## Resumen de Comandos Principales

### [Servidor Hetzner - SSH]

```bash
# Estado
docker compose -f infra/docker-compose.prod.yml ps

# Iniciar
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

# Detener
docker compose -f infra/docker-compose.prod.yml down

# Logs
docker compose -f infra/docker-compose.prod.yml logs -f

# Reiniciar
docker compose -f infra/docker-compose.prod.yml restart

# Reconstruir
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

# Actualizar código
git pull origin main && docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build && docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d
```

---

## Contacto y Soporte

Para problemas o preguntas:
- Revisar logs: `docker compose -f infra/docker-compose.prod.yml logs`
- Verificar .env.prod: Asegurate que todas las contraseñas y URLs son correctas
- Verificar firewall: `ufw status`
- Verificar puertos: `netstat -tuln`

---

**Última actualización:** Mayo 2026
**Versión:** 1.0.0
