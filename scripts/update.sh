#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════════
# Sisteem Opdateer Script
# Opdateer: apt pakkette, Docker images, npm globale pakkette
# Gebruik: sudo bash update.sh
# Outomaties: Voeg by cron: 0 3 * * 0 /usr/local/bin/update.sh
# ═══════════════════════════════════════════════════════════════════════════════
set -euo pipefail

LOG_FILE="/var/log/jordan-update.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()  { local msg="[$TIMESTAMP] [✓] $*"; echo -e "${GREEN}$msg${NC}"; echo "$msg" >> "$LOG_FILE"; }
warn() { local msg="[$TIMESTAMP] [!] $*"; echo -e "${YELLOW}$msg${NC}"; echo "$msg" >> "$LOG_FILE"; }
info() { local msg="[$TIMESTAMP] [→] $*"; echo -e "${BLUE}$msg${NC}"; echo "$msg" >> "$LOG_FILE"; }

if [[ $EUID -ne 0 ]]; then
    echo "Gebruik: sudo bash $0"
    exit 1
fi

echo "" | tee -a "$LOG_FILE"
echo "════════════════════════════════════════" | tee -a "$LOG_FILE"
echo "  Sisteem Opdatering — $TIMESTAMP" | tee -a "$LOG_FILE"
echo "════════════════════════════════════════" | tee -a "$LOG_FILE"

# ─── APT PAKKETTE ─────────────────────────────────────────────────────────────
info "Opdateer apt pakkette..."
apt-get update -qq 2>&1 | tee -a "$LOG_FILE"
apt-get upgrade -y 2>&1 | tee -a "$LOG_FILE"
apt-get autoremove -y 2>&1 | tee -a "$LOG_FILE"
apt-get autoclean 2>&1 | tee -a "$LOG_FILE"
log "apt pakkette opgedateer."

# ─── DOCKER IMAGES ────────────────────────────────────────────────────────────
if command -v docker &>/dev/null; then
    info "Opdateer Docker images..."
    # Haal alle lopende images se nuwe weergawes
    IMAGES=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep -v "<none>" | sort -u)
    if [[ -n "$IMAGES" ]]; then
        while IFS= read -r image; do
            docker pull "$image" 2>&1 | tee -a "$LOG_FILE" || warn "Kon nie $image opdateer nie"
        done <<< "$IMAGES"
        log "Docker images opgedateer."

        # Verwyder ou images
        docker image prune -f 2>&1 | tee -a "$LOG_FILE"
        log "Ou Docker images verwyder."
    else
        info "Geen Docker images om op te dateer nie."
    fi
else
    warn "Docker nie geïnstalleer nie — oorgeslaan."
fi

# ─── NPM GLOBALE PAKKETTE ─────────────────────────────────────────────────────
if command -v npm &>/dev/null; then
    info "Opdateer npm globale pakkette..."
    npm update -g 2>&1 | tee -a "$LOG_FILE" || warn "npm update het gefaal"
    log "npm globale pakkette opgedateer."
else
    warn "npm nie geïnstalleer nie — oorgeslaan."
fi

# ─── PIP GLOBALE PAKKETTE ─────────────────────────────────────────────────────
if command -v pip3 &>/dev/null; then
    info "Opdateer pip pakkette..."
    pip3 list --outdated --format=freeze 2>/dev/null \
        | grep -v "^\-e" \
        | cut -d = -f 1 \
        | xargs -r pip3 install --upgrade 2>&1 | tee -a "$LOG_FILE" || warn "pip update het gefaal"
    log "pip pakkette opgedateer."
fi

# ─── HERLAAI DIENSTE ──────────────────────────────────────────────────────────
if [[ -f /var/run/reboot-required ]]; then
    warn "Stelsel herlaai benodig! Voer uit: sudo reboot"
    echo "[$TIMESTAMP] [!] HERLAAI BENODIG" >> "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
log "Opdatering voltooi. Log: $LOG_FILE"
echo "" | tee -a "$LOG_FILE"
