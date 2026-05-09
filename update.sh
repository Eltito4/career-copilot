#!/bin/bash

# ============================================================================
# Career Copilot - Update Script
# Este script actualiza el código y reinicia los servicios
# Uso: bash update.sh
# ============================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

# Verificar que estamos en el directorio correcto
if [ ! -f "infra/docker-compose.prod.yml" ]; then
    print_error "Este script debe ejecutarse desde /opt/career-copilot"
    exit 1
fi

# ============================================================================
# Paso 1: Descargar cambios
# ============================================================================
print_header "Paso 1: Descargar Cambios de Git"

git pull origin main
print_success "Cambios descargados"

# ============================================================================
# Paso 2: Mostrar cambios
# ============================================================================
print_header "Paso 2: Cambios Detectados"

echo "Últimos 3 commits:"
git log --oneline -3
echo ""

# ============================================================================
# Paso 3: Reconstruir imágenes
# ============================================================================
print_header "Paso 3: Reconstruir Imágenes Docker"

print_warning "Esto puede tardar varios minutos..."

docker compose --env-file .env.prod -f infra/docker-compose.prod.yml build

print_success "Imágenes reconstruidas"

# ============================================================================
# Paso 4: Reiniciar servicios
# ============================================================================
print_header "Paso 4: Reiniciar Servicios"

docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up -d

print_success "Servicios reiniciados"

# ============================================================================
# Paso 5: Verificar estado
# ============================================================================
print_header "Paso 5: Verificar Estado"

echo ""
docker compose -f infra/docker-compose.prod.yml ps
echo ""

sleep 5

# Check health
HEALTH=$(curl -s http://localhost:8000/health || echo "fail")

if echo "$HEALTH" | grep -q "healthy"; then
    print_success "Aplicación respondiendo correctamente"
else
    print_warning "Verificando logs..."
    docker compose -f infra/docker-compose.prod.yml logs --tail 20 api
fi

print_header "Actualización Completada ✓"

echo "Para ver logs completos:"
echo "docker compose -f infra/docker-compose.prod.yml logs -f"
