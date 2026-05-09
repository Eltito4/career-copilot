# Documentación - Career Copilot Deployment

Índice completo de documentación para desarrollo, testing y despliegue.

## 📚 Documentos Disponibles

### 1. **[docs/deploy-hetzner.md](deploy-hetzner.md)** - Guía Completa de Despliegue
**Tamaño:** Completo | **Tiempo lectura:** 30-40 min

Guía paso a paso detallada para desplegar en Hetzner:
- ✅ Instalación de Docker
- ✅ Configuración de Firewall UFW
- ✅ Git clone y setup
- ✅ Variables de entorno
- ✅ Build y deploy con Docker Compose
- ✅ Monitoreo y logs
- ✅ Backup y mantenimiento
- ✅ Troubleshooting detallado

**Cuándo usar:** Primera vez desployando, necesitas detalles completos

---

### 2. **[docs/quick-reference.md](quick-reference.md)** - Referencia Rápida
**Tamaño:** Compacto | **Tiempo lectura:** 5 min

Resumen rápido de comandos y checklist:
- ⚡ Flujo TL;DR
- ⚡ Comandos principales
- ⚡ Troubleshooting rápido
- ⚡ Variables críticas
- ⚡ Checklist de despliegue

**Cuándo usar:** Ya lo has deployado, solo necesitas los comandos

---

### 3. **[docs/nginx-config.md](nginx-config.md)** - Configuración Nginx
**Tamaño:** Referencia | **Tiempo lectura:** 15 min

Configuraciones de Nginx como reverse proxy:
- 🔧 HTTP (testing)
- 🔧 HTTPS con Let's Encrypt
- 🔧 Security headers
- 🔧 SSL/TLS
- 🔧 Troubleshooting

**Cuándo usar:** Necesitas servir con tu dominio y SSL

---

### 4. **[BUILD.md](../BUILD.md)** - Construcción Local
**Tamaño:** Pequeño | **Tiempo lectura:** 10 min

Cómo construir y probar localmente:
- 🔨 Requisitos previos
- 🔨 Build de Docker
- 🔨 Servicios y testing
- 🔨 Logs y debugging
- 🔨 Troubleshooting local

**Cuándo usar:** Desarrollar o probar cambios localmente

---

### 5. **[README.md](../README.md)** - Visión General
**Tamaño:** Resumen | **Tiempo lectura:** 5 min

Descripción general del proyecto:
- 📋 Estructura
- 📋 Configuración
- 📋 Despliegue rápido
- 📋 Notas de seguridad

**Cuándo usar:** Entender la estructura general

---

## 🚀 Scripts Automatizados

### 1. **[install.sh](../install.sh)** - Instalación Completa
Automatiza todo el setup en Hetzner de una vez.

```bash
# En el servidor Hetzner
bash install.sh https://github.com/tuusuario/career-copilot.git
```

**Qué hace:**
- Sistema actualizado
- Docker instalado
- UFW firewall configurado
- Repositorio clonado
- .env.prod con contraseñas seguras
- Imágenes construidas
- Servicios iniciados

---

### 2. **[update.sh](../update.sh)** - Actualización de Código
Script para descargar cambios y reiniciar.

```bash
# En el servidor Hetzner
bash update.sh
```

**Qué hace:**
- Git pull
- Reconstruir imágenes
- Reiniciar servicios
- Verificar salud

---

## 📖 Flujos Recomendados

### Flujo 1: Primera instalación (Principiante)

```
1. Leer: README.md (entender qué es)
   ↓
2. Leer: docs/deploy-hetzner.md (Paso 1-3)
   ↓
3. Usar: install.sh (automatizar)
   ↓
4. Leer: docs/deploy-hetzner.md (Paso 10+)
   ↓
5. Guardar: docs/quick-reference.md
```

**Tiempo total:** ~1.5-2 horas

---

### Flujo 2: Instalación manual (Experimentado)

```
1. Leer: docs/deploy-hetzner.md (Paso 1-9)
   ↓
2. Ejecutar comandos manualmente
   ↓
3. Guardar: docs/quick-reference.md
```

**Tiempo total:** ~1-1.5 horas

---

### Flujo 3: Futuras actualizaciones

```
1. Hacer cambios locales
   ↓
2. git push origin main
   ↓
3. En servidor: bash update.sh
   ↓
4. Verificar: curl https://tudominio.com/health
   ↓
5. Ver logs si hay problemas: docs/quick-reference.md
```

**Tiempo total:** ~5-10 min

---

### Flujo 4: Desarrollo local

```
1. Leer: BUILD.md
   ↓
2. docker compose build
   ↓
3. docker compose up -d
   ↓
4. Hacer cambios
   ↓
5. Reiniciar servicios necesarios
```

**Tiempo total:** Variable

---

## 🔍 Búsqueda Rápida

### "Necesito instalar en Hetzner"
→ [docs/deploy-hetzner.md](deploy-hetzner.md)

### "Necesito comandos Docker rápidos"
→ [docs/quick-reference.md](quick-reference.md)

### "Necesito HTTPS/SSL"
→ [docs/nginx-config.md](nginx-config.md)

### "Necesito desarrollar localmente"
→ [BUILD.md](../BUILD.md)

### "Algo no funciona"
→ [docs/deploy-hetzner.md - Paso 14 (Troubleshooting)](deploy-hetzner.md#paso-14-troubleshooting)

### "Necesito automatizar la instalación"
→ [install.sh](../install.sh)

### "Necesito actualizar el código"
→ [update.sh](../update.sh)

---

## ✅ Checklist de Lectura

Según tu caso:

### Soy nuevo en el proyecto
- [ ] README.md (5 min)
- [ ] BUILD.md (10 min)
- [ ] Explorar estructura local

### Necesito desplegar en Hetzner
- [ ] docs/deploy-hetzner.md Paso 1-3 (15 min)
- [ ] Preparar repositorio Git (10 min)
- [ ] Ejecutar install.sh (15 min)
- [ ] docs/deploy-hetzner.md Paso 10+ (15 min)
- [ ] docs/quick-reference.md (5 min)

### Ya tengo desplegado
- [ ] docs/quick-reference.md (5 min)
- [ ] Guardar para referencia rápida

---

## 📞 Soporte Rápido

| Pregunta | Respuesta |
|----------|-----------|
| ¿Cómo instalo? | `docs/deploy-hetzner.md` o `bash install.sh` |
| ¿Cómo actualizo? | `bash update.sh` |
| ¿Cómo debuggeo? | `docs/quick-reference.md` → Comandos |
| ¿Cómo agrego SSL? | `docs/nginx-config.md` |
| ¿Algo no funciona? | `docker compose logs -f api` |

---

**Última actualización:** Mayo 2026 | **Versión:** 1.0.0

Para más información sobre el proyecto, ver [README.md](../README.md)
