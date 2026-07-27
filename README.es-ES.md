# 📱 Cloud Phone - Emulador de Android Auto-Hospedado

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue?logo=docker)](https://www.docker.com/)
[![GitHub Stars](https://img.shields.io/github/stars/0xN404T/cloud-phone?style=social)](https://github.com/0xN404T/cloud-phone)

**Ejecuta Android en tu navegador — ¡sin necesidad de teléfono!**

[Características](#-características) • [Inicio Rápido](#-inicio-rápido) • [Documentación](#-documentación) • [Seguridad](#-seguridad)

</div>

---

## 🎯 ¿Qué es Cloud Phone?

Cloud Phone es un **emulador de Android basado en Docker** al que se puede acceder a través del navegador. Es ideal para:

- 📚 **Hacer tareas** que requieran aplicaciones de Android
- 🧪 **Probar aplicaciones** sin necesidad de un teléfono físico
- 🎮 **Jugar juegos de Android** en el navegador
- 🔧 **Desarrollo** con acceso completo a ADB

**Existen 2 versiones:**
- **Cloud Phone** — Versión completa, requiere KVM (ej. Oracle Cloud Free Tier)
- **[Cloud Phone Lite](README-LITE.md)** — Optimizado para VPS sin KVM (ej. Student VPS)

## ✨ Características

### Características Principales
- 🌐 **Interfaz Web** — acceso a Android directamente desde el navegador
- 📱 **Soporte ARM64** — permite instalar apps ARM/ARM64
- 🔑 **Root + Magisk** — acceso root completo
- 🛒 **Google Play Store** — instala apps desde la Play Store
- 🖥️ **ADB Remoto** — conéctate desde cualquier lugar
- 📹 **Grabación de Pantalla** — graba la pantalla del emulador

### Características de Seguridad
- 🔒 **Almacenamiento Encriptado** — los datos del emulador están cifrados
- 🛡️ **Aislamiento de Red** — el emulador se encuentra en una red separada
- 🔐 **VPN Opcional** — posibilidad de integrar WireGuard
- 📋 **Logs de Acceso** — todos los accesos quedan registrados
- 🔄 **Backup Automático** — copias de seguridad automáticas en la nube

### Rendimiento
- ⚡ **Aceleración de Hardware** — usa KVM para un rendimiento máximo
- 🎨 **GPU Passthrough** — soporte para renderizado de GPU
- 💾 **Snapshot** — guarda y restaura el estado del emulador
- 📊 **Monitoreo de Recursos** — monitoriza el uso de CPU/RAM

## 🚀 Inicio Rápido

### Prerrequisitos

| Requisito | Cloud Phone (Full) | Cloud Phone Lite |
|------------|-------------------|------------------|
| KVM | ✅ Requerido | ❌ No necesario |
| CPU | 2+ núcleos | 1+ núcleo |
| RAM | 4+ GB | 2+ GB |
| Almacenamiento | 20+ GB | 10+ GB |
| Rendimiento | 60+ FPS | 15-30 FPS |
| Ideal para | Gaming, apps pesadas | Tareas básicas, Testing |

**Elige tu versión:**
- **Versión completa** $\rightarrow$ KVM requerido $\rightarrow$ [Inicio Rápido](#inicio-rápido-1)
- **[Versión Lite](README-LITE.md)** $\rightarrow$ No requiere KVM $\rightarrow$ [Guía para Student VPS](README-LITE.md)

| Requisito | Mínimo | Recomendado |
|------------|---------|-------------|
| CPU | 2 núcleos | 4+ núcleos |
| RAM | 4 GB | 8+ GB |
| Almacenamiento | 20 GB | 50+ GB |
| KVM | Requerido | Requerido |

**Verificar soporte de KVM:**
```bash
egrep -c '(vmx|svm)' /proc/cpuinfo
# Salida > 0 = KVM soportado
```

### Instalación

**1. Clonar repositorio:**
```bash
git clone https://github.com/0xN404T/cloud-phone.git
cd cloud-phone
```

**2. Configurar entorno:**
```bash
cp .env.example .env
nano .env  # Editar configuración
```

**3. Iniciar emulador:**
```bash
docker compose up -d
```

**4. Acceso:**
- Interfaz Web: `http://localhost:8000`
- ADB: `adb connect localhost:5555`

### Primer Inicio

El primer inicio tarda entre **5-10 minutos** (instala el sistema Android). Verifica el progreso:
```bash
docker compose logs -f cloud-phone
```

Espera el mensaje: `✅ Emulator ready!`

## 📖 Documentación

- [README.md](README.md) — Descripción general e inicio rápido
- [SECURITY.md](SECURITY.md) — Política de seguridad y advertencias ⚠️
- [FAQ.md](FAQ.md) — Preguntas frecuentes
- [CHANGELOG.md](CHANGELOG.md) — Historial de versiones
- [CONTRIBUTING.md](CONTRIBUTING.md) — Cómo contribuir
- [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) — Guías de proveedores de nube
- [LICENSE](LICENSE) — Licencia MIT

### Configuración

Edita el archivo `.env`:

```env
# Display Settings
SCREEN_RESOLUTION=1280x720
SCREEN_DENSITY=240
RAM_SIZE=4096

# Features
ROOT_ENABLED=true
GAPPS_ENABLED=true
ARM_TRANSLATION=true

# Security
VPN_ENABLED=false
VPN_CONFIG=./vpn/wireguard.conf
AUTO_BACKUP=true
BACKUP_SCHEDULE=daily

# Access
WEB_PORT=8000
ADB_PORT=5555
AUTH_ENABLED=true
AUTH_PASSWORD=your_secure_password
```

### Comandos de Docker

```bash
# Iniciar
docker compose up -d

# Detener
docker compose down

# Reiniciar
docker compose restart

# Ver logs
docker compose logs -f

# Acceso a la shell
docker compose exec cloud-phone bash

# Backup
docker compose exec cloud-phone /scripts/backup.sh

# Restaurar
docker compose exec cloud-phone /scripts/restore.sh backup.tar.gz
```

### Comandos ADB

```bash
# Conectar
adb connect localhost:5555

# Listar dispositivos
adb devices

# Instalar APK
adb install app.apk

# Descargar archivos (pull)
adb pull /sdcard/file.txt

# Subir archivos (push)
adb push file.txt /sdcard/

# Grabar pantalla
adb shell screenrecord /sdcard/recording.mp4
```

### Snapshots

```bash
# Crear snapshot
docker compose exec cloud-phone /scripts/snapshot.sh create "my-snapshot"

# Listar snapshots
docker compose exec cloud-phone /scripts/snapshot.sh list

# Restaurar snapshot
docker compose exec cloud-phone /scripts/snapshot.sh restore "my-snapshot"
```

## 🔒 Seguridad

### ⚠️ ADVERTENCIAS IMPORTANTES

**¡NO lo expongas a internet sin protección!** Cloud Phone otorga acceso total al emulador de Android.

**ANTES del despliegue:**
1. Cambia todas las contraseñas en `.env`
2. Usa una VPN para el acceso remoto
3. No lo uses para datos sensibles (banca, correo principal)

**¡Lee [SECURITY.md](SECURITY.md) para obtener una guía completa!**

### Mejores Prácticas

1. **Cambiar la contraseña predeterminada** — edita `AUTH_PASSWORD` en `.env`
2. **Habilitar VPN** — para acceso remoto, usa WireGuard
3. **Reglas de Firewall** — expón únicamente los puertos 8000 y 5555
4. **Backups regulares** — habilita `AUTO_BACKUP`
5. **Monitorear logs** — revisa `docker compose logs` regularmente

### Seguridad de Red

```
┌─────────────────────────────────────────┐
│            Tu Servidor                  │
│  ┌─────────────────────────────────┐   │
│  │         Red de Docker          │   │
│  │  ┌─────────┐    ┌─────────┐    │   │
│  │  │ Android │────│ scrcpy  │    │   │
│  │  │Emulador │    │  Web    │    │   │
│  │  └────┬────┘    └────┬────┘    │   │
│  │       │              │         │   │
│  └───────┼──────────────┼─────────┘   │
│          │              │             │
│     Puerto 5555    Puerto 8000         │
│          │              │             │
└──────────┼──────────────┼─────────────┘
           │              │
      [Firewall]     [Firewall]
           │              │
        Solo ADB      Solo Web
```

### Estrategia de Backup

Los backups se almacenan en `./backups/` con marca de tiempo:
```
backups/
├── cloud-phone-2026-05-31_12-00-00.tar.gz
├── cloud-phone-2026-06-01_12-00-00.tar.gz
└── ...
```

## 🌍 Opciones de Despliegue

### Opciones de Capa Gratuita (Free Tier)

| Proveedor | Especificaciones | KVM | Capa Gratuita |
|-----------|-----------------|-----|---------------|
| Oracle Cloud | 4 ARM cores, 24GB RAM | ✅ | Always Free |
| Google Cloud | e2-micro | ✅ | $300 crédito |
| AWS | t2.micro | ✅ | 12 meses gratis |
| Azure | B1s | ✅ | $200 crédito |

### Recomendado: Oracle Cloud Free Tier

```bash
# 1. Crear cuenta de Oracle Cloud
# 2. Lanzar instancia Ampere A1 (ARM)
# 3. SSH a la instancia
# 4. Instalar Docker
sudo apt update
sudo apt install docker.io docker-compose-v2 -y
sudo usermod -aG docker $USER

# 5. Clonar y ejecutar
git clone https://github.com/0xN404T/cloud-phone.git
cd cloud-phone
docker compose up -d
```

## 🛠️ Solución de Problemas

### El emulador no inicia

```bash
# Verificar KVM
egrep -c '(vmx|svm)' /proc/cpuinfo

# Verificar logs de Docker
docker compose logs cloud-phone

# Reiniciar
docker compose down
docker compose up -d
```

### Rendimiento lento

```bash
# Aumentar RAM en .env
RAM_SIZE=8192

# Habilitar aceleración KVM
KVM_ENABLED=true
```

### No se puede conectar vía ADB

```bash
# Verificar si el emulador está corriendo
docker compose ps

# Reiniciar ADB
adb kill-server
adb start-server
adb connect localhost:5555
```

## 📝 Licencia

Este proyecto está licenciado bajo la Licencia MIT; consulta el archivo [LICENSE](LICENSE).

## 🙏 Créditos

Basado en:
- [dockerify-android](https://github.com/Shmayro/dockerify-android) — Emulador de Android en Docker
- [ws-scrcpy](https://github.com/nicehash/ws-scrcpy) — scrcpy basado en web
- [Magisk](https://github.com/topjohnwu/Magisk) — Solución de root
- [MicroG](https://microg.org/) — Alternativa a Google Play Services

## 📧 Soporte

- Issues de GitHub: [Crear Issue](https://github.com/0xN404T/cloud-phone/issues)
- Telegram: @aiueth

---

<div align="center">
Hecho con ❤️ por <a href="https://github.com/0xN404T">0xN404T</a>
</div>
