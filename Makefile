# Cloud Phone - Makefile
# Quick commands for managing Cloud Phone

.PHONY: help build start stop restart logs status shell adb backup restore clean

# Default target
help:
	@echo "📱 Cloud Phone Commands"
	@echo "====================="
	@echo ""
	@echo "Setup:"
	@echo "  make setup       - Initial setup (creates .env, directories)"
	@echo "  make build       - Build Docker images"
	@echo ""
	@echo "Control:"
	@echo "  make start       - Start Cloud Phone"
	@echo "  make stop        - Stop Cloud Phone"
	@echo "  make restart     - Restart Cloud Phone"
	@echo ""
	@echo "Monitoring:"
	@echo "  make logs        - View logs (follow mode)"
	@echo "  make status      - Check status & health"
	@echo "  make shell       - Open shell in container"
	@echo ""
	@echo "ADB:"
	@echo "  make adb         - Connect to ADB"
	@echo "  make adb-shell   - Open ADB shell"
	@echo ""
	@echo "Backup:"
	@echo "  make backup      - Create backup"
	@echo "  make restore     - Restore from latest backup"
	@echo "  make snapshots   - List snapshots"
	@echo ""
	@echo "Advanced:"
	@echo "  make vpn         - Start with VPN"
	@echo "  make monitoring  - Start with monitoring"
	@echo "  make clean       - Remove all data"

# Setup
setup:
	@chmod +x setup.sh
	@sudo ./setup.sh

# Build
build:
	docker compose build --no-cache

# Start
start:
	docker compose up -d
	@echo "✅ Cloud Phone started!"
	@echo "🌐 Web: http://localhost:$$(grep WEB_PORT .env | cut -d= -f2 || echo 8000)"

# Stop
stop:
	docker compose down
	@echo "✅ Cloud Phone stopped"

# Restart
restart: stop start

# Logs
logs:
	docker compose logs -f

# Status
status:
	@echo "📊 Cloud Phone Status"
	@echo "===================="
	@docker compose ps
	@echo ""
	@echo "🏥 Health Check:"
	@docker compose exec cloud-phone /opt/scripts/health-check.sh 2>/dev/null || echo "  ❌ Not healthy"
	@echo ""
	@echo "💾 Disk Usage:"
	@du -sh data/ backups/ 2>/dev/null || echo "  No data"

# Shell
shell:
	docker compose exec cloud-phone bash

# ADB
adb:
	adb connect localhost:$$(grep ADB_PORT .env | cut -d= -f2 || echo 5555)

adb-shell: adb
	adb shell

# Backup
backup:
	docker compose exec cloud-phone /opt/scripts/backup.sh

# Restore
restore:
	@echo "Available backups:"
	@ls -lh backups/cloud-phone-*.tar.gz 2>/dev/null || echo "  No backups"
	@echo ""
	@read -p "Enter backup filename: " file; \
	docker compose exec cloud-phone /opt/scripts/restore.sh /backups/$$file

# Snapshots
snapshots:
	docker compose exec cloud-phone /opt/scripts/snapshot.sh list

# VPN
vpn:
	docker compose --profile vpn up -d
	@echo "✅ Cloud Phone with VPN started"

# Monitoring
monitoring:
	docker compose --profile monitoring up -d
	@echo "✅ Cloud Phone with monitoring started"
	@echo "📊 Prometheus: http://localhost:9090"
	@echo "📈 Grafana: http://localhost:3000"

# Clean
clean:
	@echo "⚠️ This will delete ALL data!"
	@read -p "Are you sure? [y/N] " confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		docker compose down -v; \
		sudo rm -rf data backups extras; \
		echo "✅ Cleaned"; \
	else \
		echo "❌ Cancelled"; \
	fi

# Pull latest images
pull:
	docker compose pull

# Update
update: pull restart
	@echo "✅ Updated to latest version"
