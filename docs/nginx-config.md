# Configuración Nginx para Career Copilot

Este archivo contiene la configuración de Nginx para servir Career Copilot en producción.

## Ubicación

Guardar en: `/etc/nginx/sites-available/career-copilot`

## Configuración Sin SSL (Pruebas)

```nginx
upstream api {
    server localhost:8000;
}

upstream web {
    server localhost:3000;
}

server {
    listen 80;
    listen [::]:80;
    server_name tudominio.com www.tudominio.com;
    
    # Logs
    access_log /var/log/nginx/career-copilot-access.log;
    error_log /var/log/nginx/career-copilot-error.log;

    # API - /api/*
    location /api/ {
        proxy_pass http://api;
        proxy_http_version 1.1;
        
        # Headers
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Connection "";
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Health check
    location /health {
        proxy_pass http://api;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }

    # Web - / (raíz)
    location / {
        proxy_pass http://web;
        proxy_http_version 1.1;
        
        # Headers
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Connection "";
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Negar acceso a archivos sensibles
    location ~ /\. {
        deny all;
    }

    location ~ ~$ {
        deny all;
    }
}
```

## Configuración Con SSL (Let's Encrypt)

```nginx
upstream api {
    server localhost:8000;
}

upstream web {
    server localhost:3000;
}

# Redirigir HTTP a HTTPS
server {
    listen 80;
    listen [::]:80;
    server_name tudominio.com www.tudominio.com;
    
    # Let's Encrypt verification
    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    # Redirigir todo a HTTPS
    location / {
        return 301 https://$server_name$request_uri;
    }
}

# HTTPS
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name tudominio.com www.tudominio.com;

    # SSL Certificates (Let's Encrypt)
    ssl_certificate /etc/letsencrypt/live/tudominio.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/tudominio.com/privkey.pem;

    # SSL Configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    # Security Headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Logs
    access_log /var/log/nginx/career-copilot-access.log;
    error_log /var/log/nginx/career-copilot-error.log;

    # API - /api/*
    location /api/ {
        proxy_pass http://api;
        proxy_http_version 1.1;
        
        # Headers
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Connection "";
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Health check
    location /health {
        proxy_pass http://api;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }

    # Web - / (raíz)
    location / {
        proxy_pass http://web;
        proxy_http_version 1.1;
        
        # Headers
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Connection "";
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Negar acceso a archivos sensibles
    location ~ /\. {
        deny all;
    }

    location ~ ~$ {
        deny all;
    }
}
```

## Instalación

### [Servidor Hetzner - SSH]

```bash
# 1. Crear archivo
sudo nano /etc/nginx/sites-available/career-copilot

# 2. Pegar configuración apropiada (con o sin SSL)

# 3. Habilitar sitio
sudo ln -s /etc/nginx/sites-available/career-copilot /etc/nginx/sites-enabled/

# 4. Probar sintaxis
sudo nginx -t

# 5. Recargar
sudo systemctl reload nginx

# 6. Ver logs
sudo tail -f /var/log/nginx/career-copilot-access.log
sudo tail -f /var/log/nginx/career-copilot-error.log
```

## SSL con Let's Encrypt

```bash
# Instalar Certbot
sudo apt install -y certbot python3-certbot-nginx

# Generar certificado
sudo certbot --nginx -d tudominio.com -d www.tudominio.com

# Renovar automáticamente
sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer

# Verificar renovación
sudo certbot renew --dry-run
```

## Troubleshooting

### Port 80/443 en uso

```bash
# Encontrar proceso
sudo netstat -tuln | grep 80
sudo netstat -tuln | grep 443

# Matar proceso
sudo kill -9 <PID>
```

### Nginx no inicia

```bash
# Ver error
sudo nginx -t

# Revisar logs
sudo journalctl -u nginx -n 20
```

### Certificado SSL no funciona

```bash
# Verificar
sudo certbot certificates

# Renovar
sudo certbot renew --force-renewal

# Recargar nginx
sudo systemctl reload nginx
```

## Test de Conectividad

```bash
# HTTP
curl -I http://tudominio.com/

# HTTPS
curl -I https://tudominio.com/

# API
curl -I https://tudominio.com/health

# Ver headers
curl -I -H "Accept: application/json" https://tudominio.com/api/profiles
```

## Monitoreo

```bash
# Logs en tiempo real
tail -f /var/log/nginx/career-copilot-access.log
tail -f /var/log/nginx/career-copilot-error.log

# Estadísticas de conexión
netstat -an | grep ESTABLISHED | wc -l

# Ver conexiones por IP
netstat -an | grep ESTABLISHED | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | sort -rn
```
