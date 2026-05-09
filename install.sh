#!/bin/bash

# ============================================================================
# Career Copilot - Hetzner Installation Script
# Este script automatiza la instalación de Career Copilot en Hetzner
# Uso: bash install.sh
# ============================================================================

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
   print_error "Este script debe ejecutarse como root (sudo bash install.sh)"
   exit 1
fi

# ============================================================================
# Paso 1: Actualizar sistema
# ============================================================================
print_header "Paso 1: Actualizar Sistema"

apt update
apt upgrade -y
print_success "Sistema actualizado"

# ============================================================================
# Paso 2: Instalar dependencias
# ============================================================================
print_header "Paso 2: Instalar Dependencias"

apt install -y curl wget git vim htop
print_success "Dependencias instaladas"

# ============================================================================
# Paso 3: Instalar Docker
# ============================================================================
print_header "Paso 3: Instalar Docker"

if command -v docker &> /dev/null; then
    print_success "Docker ya está instalado"
else
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    print_success "Docker instalado"
fi

# Verificar Docker
docker --version
docker compose version

# ============================================================================
# Paso 4: Configurar UFW Firewall
# ============================================================================
print_header "Paso 4: Configurar Firewall UFW"

ufw enable --force
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp

print_success "Firewall configurado"
print_warning "Puertos permitidos: 22 (SSH), 80 (HTTP), 443 (HTTPS)"

# ============================================================================
# Paso 5: Clonar repositorio
# ============================================================================
print_header "Paso 5: Clonar Repositorio"

REPO_URL="${1:-}"
if [ -z "$REPO_URL" ]; then
    print_error "Debe proporcionar la URL del repositorio como argumento"
    echo "Uso: bash install.sh https://github.com/tuusuario/career-copilot.git"
    exit 1
fi

APP_DIR="/opt/career-copilot"
mkdir -p $APP_DIR
cd $APP_DIR

git clone $REPO_URL .
print_success "Repositorio clonado en $APP_DIR"

# ============================================================================
# Paso 6: Crear archivo .env.prod
# ============================================================================
print_header "Paso 6: Configurar Variables de Entorno"

if [ ! -f ".env.prod" ]; then
    print_warning "Archivo .env.prod no existe"
    print_warning "Generando contraseñas seguras..."
    
    # Generate secure passwords
    POSTGRES_PASSWORD=$(openssl rand -base64 32)
    REDIS_PASSWORD=$(openssl rand -base64 32)
    SECRET_KEY=$(openssl rand -hex 32)
    API_KEY=$(openssl rand -hex 32)
    
    # Create .env.prod
    cat > .env.prod <<EOF
# ===========================
# PostgreSQL Configuration
# ===========================
POSTGRES_DB=career_copilot
POSTGRES_USER=postgres
POSTGRES_PASSWORD=$POSTGRES_PASSWORD
POSTGRES_PORT=5432

# ===========================
# Redis Configuration
# ===========================
REDIS_PASSWORD=$REDIS_PASSWORD
REDIS_PORT=6379

# ===========================
# API Configuration
# ===========================
API_PORT=8000
DATABASE_URL=postgresql://postgres:$POSTGRES_PASSWORD@postgres:5432/career_copilot
REDIS_URL=redis://:$REDIS_PASSWORD@redis:6379/0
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
# Security
# ===========================
SECRET_KEY=$SECRET_KEY
API_KEY=$API_KEY
EOF
    
    chmod 600 .env.prod
    print_success ".env.prod creado con contraseñas seguras"
    print_warning "⚠️  IMPORTANTE: Editar .env.prod y cambiar:"
    echo "   - CORS_ORIGINS"
    echo "   - NEXT_PUBLIC_API_URL"
    echo ""
    echo "   Usar: nano .env.prod"
else
    print_success ".env.prod ya existe"
fi

# ============================================================================
# Paso 7: Construir imágenes Docker
# ============================================================================
print_header "Paso 7: Construir Imágenes Docker"

print_warning "Esto puede tardar 10-15 minutos. Espera..."

docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

print_success "Imágenes construidas"

# ============================================================================
# Paso 8: Iniciar servicios
# ============================================================================
print_header "Paso 8: Iniciar Servicios"

docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

print_success "Servicios iniciados"

# ============================================================================
# Paso 9: Verificar estado
# ============================================================================
print_header "Paso 9: Verificar Estado de Servicios"

echo ""
docker compose -f infra/docker-compose.prod.yml ps
echo ""

# Wait for services to be healthy
print_warning "Esperando que los servicios estén saludables..."
sleep 10

# Check health
HEALTH=$(curl -s http://localhost:8000/health || echo "fail")

if echo "$HEALTH" | grep -q "healthy"; then
    print_success "API respondiendo correctamente"
else
    print_warning "API aún iniciando, verificar logs:"
    echo "docker compose -f infra/docker-compose.prod.yml logs api"
fi

# ============================================================================
# Resumen
# ============================================================================
print_header "Instalación Completada ✓"

echo "Career Copilot está listo en: $APP_DIR"
echo ""
echo "Próximos pasos:"
echo "1. Editar variables de entorno:"
echo "   nano $APP_DIR/.env.prod"
echo ""
echo "2. Configurar tu dominio:"
echo "   - CORS_ORIGINS"
echo "   - NEXT_PUBLIC_API_URL"
echo ""
echo "3. Instalar y configurar Nginx/Certbot (HTTPS)"
echo ""
echo "4. Ver logs:"
echo "   docker compose -f $APP_DIR/infra/docker-compose.prod.yml logs -f"
echo ""
echo "5. Ver documentación completa:"
echo "   cat $APP_DIR/docs/deploy-hetzner.md"
echo ""

print_success "Instalación exitosa"
