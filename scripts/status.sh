#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════════
# Sisteem Status Script
# Wys: CPU, RAM, skyf, Docker containers, SSH verbindings, uptime
# Gebruik: bash status.sh
# ═══════════════════════════════════════════════════════════════════════════════

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

divider() { echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; }

echo ""
echo -e "${BOLD}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║          Jordan Ubuntu — Sisteem Status          ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════════════╝${NC}"
echo -e "  $(date '+%A, %d %B %Y %H:%M:%S')"
echo ""

# ─── STELSEL INFO ─────────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}Stelsel${NC}"
divider
echo -e "  Gasheer:     $(hostname)"
echo -e "  OS:          $(lsb_release -d 2>/dev/null | cut -f2 || cat /etc/os-release | grep PRETTY | cut -d'"' -f2)"
echo -e "  Kern:        $(uname -r)"
echo -e "  Opstart:     $(uptime -s 2>/dev/null || who -b | awk '{print $3, $4}')"
echo -e "  Tyd aan:     $(uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1}')"
echo ""

# ─── NETWERK ──────────────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}Netwerk${NC}"
divider
# IP adresse
if command -v ip &>/dev/null; then
    ip addr show | grep "inet " | grep -v "127.0.0.1" | while read -r line; do
        IFACE=$(echo "$line" | awk '{print $NF}')
        ADDR=$(echo "$line" | awk '{print $2}')
        echo -e "  $IFACE: $ADDR"
    done
elif command -v ifconfig &>/dev/null; then
    ifconfig | grep "inet " | grep -v "127.0.0.1" | awk '{print "  " $1 ": " $2}'
fi
echo ""

# ─── CPU GEBRUIK ──────────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}CPU${NC}"
divider
CORES=$(nproc 2>/dev/null || grep -c ^processor /proc/cpuinfo)
CPU_MODEL=$(grep "model name" /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)
LOAD=$(uptime | awk -F'load average:' '{print $2}' | xargs)
echo -e "  Kerne:       $CORES"
echo -e "  Model:       ${CPU_MODEL:-Onbekend}"
echo -e "  Vrag:        $LOAD (1m, 5m, 15m)"
echo ""

# ─── RAM GEBRUIK ──────────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}RAM${NC}"
divider
if command -v free &>/dev/null; then
    TOTAL=$(free -h | awk '/^Mem:/{print $2}')
    USED=$(free -h | awk '/^Mem:/{print $3}')
    FREE=$(free -h | awk '/^Mem:/{print $4}')
    PCT=$(free | awk '/^Mem:/{printf "%.0f", $3/$2*100}')

    # Kleur gebaseer op gebruik
    if [[ $PCT -gt 85 ]]; then
        COLOR=$RED
    elif [[ $PCT -gt 70 ]]; then
        COLOR=$YELLOW
    else
        COLOR=$GREEN
    fi

    echo -e "  Totaal:      $TOTAL"
    echo -e "  Gebruik:     ${COLOR}$USED ($PCT%)${NC}"
    echo -e "  Vry:         $FREE"
fi
echo ""

# ─── SKYF GEBRUIK ─────────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}Skyf${NC}"
divider
df -h | grep -E "^/dev|^Filesystem" | while read -r line; do
    if echo "$line" | grep -q "^Filesystem"; then
        echo -e "  $line"
    else
        PCT=$(echo "$line" | awk '{print $5}' | tr -d '%')
        if [[ $PCT -gt 85 ]]; then
            echo -e "  ${RED}$line${NC}"
        elif [[ $PCT -gt 70 ]]; then
            echo -e "  ${YELLOW}$line${NC}"
        else
            echo -e "  $line"
        fi
    fi
done
echo ""

# ─── SSH VERBINDINGS ──────────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}SSH Verbindings${NC}"
divider
SSH_COUNT=$(who | grep -v "^$" | wc -l)
SSH_PORT=$(grep "^Port" /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}' || echo "22")
SSH_STATUS=$(systemctl is-active ssh 2>/dev/null || systemctl is-active sshd 2>/dev/null || echo "onbekend")

echo -e "  Diens:       $SSH_STATUS"
echo -e "  Poort:       $SSH_PORT"
echo -e "  Verbindings: $SSH_COUNT"
if [[ $SSH_COUNT -gt 0 ]]; then
    who | while read -r session; do
        echo -e "  → $session"
    done
fi
echo ""

# ─── DOCKER STATUS ────────────────────────────────────────────────────────────
if command -v docker &>/dev/null; then
    divider
    echo -e "  ${BOLD}Docker${NC}"
    divider
    DOCKER_STATUS=$(systemctl is-active docker 2>/dev/null || echo "onbekend")
    echo -e "  Diens:       $DOCKER_STATUS"

    if [[ "$DOCKER_STATUS" == "active" ]]; then
        RUNNING=$(docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null | tail -n +2)
        if [[ -n "$RUNNING" ]]; then
            echo -e "  Lopende containers:"
            echo "$RUNNING" | while read -r container; do
                echo -e "    ${GREEN}▶${NC} $container"
            done
        else
            echo -e "  Geen lopende containers nie."
        fi

        TOTAL_CONTAINERS=$(docker ps -a --quiet 2>/dev/null | wc -l)
        TOTAL_IMAGES=$(docker images --quiet 2>/dev/null | wc -l)
        echo -e "  Totale containers: $TOTAL_CONTAINERS | Images: $TOTAL_IMAGES"
    fi
    echo ""
fi

# ─── LAASTE AANMELDINGS ───────────────────────────────────────────────────────
divider
echo -e "  ${BOLD}Laaste Aanmeldings${NC}"
divider
last -n 5 2>/dev/null | head -5 | while read -r line; do
    echo -e "  $line"
done
echo ""

divider
echo ""
