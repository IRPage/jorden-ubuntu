#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════════
# SSH Bediener Opstelling Script
# Vir Jorden se Ubuntu Rekenaar
# Gebruik: sudo bash setup-ssh-server.sh [--port 22|2222]
# ═══════════════════════════════════════════════════════════════════════════════
set -euo pipefail

# Kleure
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()  { echo -e "${GREEN}[✓]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[✗]${NC} $*" >&2; }
info() { echo -e "${BLUE}[→]${NC} $*"; }

# ─── KONTROLEER ROOT ──────────────────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
    err "Hierdie script moet as root of met sudo uitgevoer word."
    echo "   Gebruik: sudo bash $0"
    exit 1
fi

# ─── ARGUMENTE ────────────────────────────────────────────────────────────────
SSH_PORT=22

while [[ $# -gt 0 ]]; do
    case "$1" in
        --port)
            SSH_PORT="$2"
            shift 2
            ;;
        *)
            shift
            ;;
    esac
done

echo ""
echo "═══════════════════════════════════════════════════"
echo "  SSH Bediener Opstelling — Poort: $SSH_PORT"
echo "═══════════════════════════════════════════════════"
echo ""

# ─── INSTALLEER OPENSSH-SERVER ────────────────────────────────────────────────
info "Installeer openssh-server..."
apt-get update -qq
apt-get install -y openssh-server
log "openssh-server geïnstalleer."

# ─── RUGSTEUN BESTAANDE KONFIGURASIE ─────────────────────────────────────────
if [[ -f /etc/ssh/sshd_config ]]; then
    BACKUP="/etc/ssh/sshd_config.backup.$(date +%Y%m%d_%H%M%S)"
    cp /etc/ssh/sshd_config "$BACKUP"
    log "Rugsteun geskep: $BACKUP"
fi

# ─── SKRYF NUWE KONFIGURASIE ──────────────────────────────────────────────────
info "Skryf SSH konfigurasie (poort $SSH_PORT)..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/sshd_config" ]]; then
    # Gebruik die meegaande sshd_config, stel poort in
    sed "s/^Port .*/Port $SSH_PORT/" "$SCRIPT_DIR/sshd_config" > /etc/ssh/sshd_config
else
    # Skryf konfigurasie direk
    cat > /etc/ssh/sshd_config << EOF
Port $SSH_PORT
AddressFamily any
ListenAddress 0.0.0.0

Protocol 2
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

PasswordAuthentication no
PermitEmptyPasswords no
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
PermitRootLogin no

MaxAuthTries 3
LoginGraceTime 60
X11Forwarding no
AllowTcpForwarding no

ClientAliveInterval 300
ClientAliveCountMax 3
TCPKeepAlive yes

SyslogFacility AUTH
LogLevel INFO

UsePAM yes
Subsystem sftp /usr/lib/openssh/sftp-server
EOF
fi
log "SSH konfigurasie geskryf."

# ─── SKEP SSH BANNER ──────────────────────────────────────────────────────────
cat > /etc/ssh/ssh_banner << 'EOF'
╔═══════════════════════════════════════════╗
║         Gemagtigde Toegang Slegs          ║
║    Unauthorised access is prohibited.    ║
╚═══════════════════════════════════════════╝
EOF
log "SSH banner geskep."

# ─── VALIDEER KONFIGURASIE ────────────────────────────────────────────────────
info "Valideer SSH konfigurasie..."
if sshd -t 2>&1; then
    log "SSH konfigurasie is geldig."
else
    err "SSH konfigurasie het foute! Herstel rugsteun..."
    if [[ -n "${BACKUP:-}" ]]; then
        cp "$BACKUP" /etc/ssh/sshd_config
    fi
    exit 1
fi

# ─── UFW FIREWALL ─────────────────────────────────────────────────────────────
info "Stel UFW firewall op vir poort $SSH_PORT..."

if command -v ufw &>/dev/null; then
    # Verwijder ou SSH reëls
    ufw delete allow 22/tcp 2>/dev/null || true
    ufw delete allow 2222/tcp 2>/dev/null || true

    # Voeg nuwe reël by
    ufw allow "$SSH_PORT/tcp" comment "SSH"
    ufw --force enable
    log "UFW poort $SSH_PORT toegelaat."
else
    warn "UFW nie gevind nie. Installeer met: sudo apt install ufw"
fi

# ─── SKEP authorized_keys STRUKTUUR ──────────────────────────────────────────
info "Stel .ssh gids op..."
CURRENT_USER="${SUDO_USER:-$USER}"
if [[ "$CURRENT_USER" != "root" ]]; then
    USER_HOME=$(eval echo "~$CURRENT_USER")
    mkdir -p "$USER_HOME/.ssh"
    touch "$USER_HOME/.ssh/authorized_keys"
    chmod 700 "$USER_HOME/.ssh"
    chmod 600 "$USER_HOME/.ssh/authorized_keys"
    chown -R "$CURRENT_USER:$CURRENT_USER" "$USER_HOME/.ssh"
    log ".ssh gids gestel vir $CURRENT_USER"
fi

# ─── HERLAAI SSH ──────────────────────────────────────────────────────────────
info "Herlaai SSH diens..."
systemctl restart ssh || systemctl restart sshd
systemctl enable ssh || systemctl enable sshd
log "SSH diens herlaai en aktiveer."

# ─── OPSOMMING ────────────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════════"
echo -e "  ${GREEN}SSH Opstelling Voltooi!${NC}"
echo "═══════════════════════════════════════════════════"
echo ""
echo "  Poort:   $SSH_PORT"
echo "  Status:  $(systemctl is-active ssh 2>/dev/null || echo 'onbekend')"
echo ""
echo -e "  ${YELLOW}Volgende stap:${NC} Voeg jou publieke sleutel by:"
echo "  cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys"
echo ""
echo "  Of vanaf Windows:"
echo "  type %USERPROFILE%\\.ssh\\id_ed25519.pub | ssh -p $SSH_PORT $CURRENT_USER@$(hostname -I | awk '{print $1}') 'cat >> ~/.ssh/authorized_keys'"
echo ""
