#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════════
# Sagteware Installasie Script
# Installeer: git, vim, curl, Docker, Node.js/npm, Python
# Gebruik: sudo bash install-software.sh
# ═══════════════════════════════════════════════════════════════════════════════
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${GREEN}[✓]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[✗]${NC} $*" >&2; }
info() { echo -e "${BLUE}[→]${NC} $*"; }
head_msg() { echo -e "\n${CYAN}━━━ $* ━━━${NC}"; }

# ─── KONTROLEER ROOT ──────────────────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
    err "Hierdie script moet as root of met sudo uitgevoer word."
    echo "   Gebruik: sudo bash $0"
    exit 1
fi

CURRENT_USER="${SUDO_USER:-$USER}"

echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║      Sagteware Installasie — Jorden Ubuntu        ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""

# ─── STAP 1: SISTEEM OPDATEER ─────────────────────────────────────────────────
head_msg "Stap 1: Sisteem Opdateer"
info "Pakkette lys opdateer..."
apt-get update -qq
info "Opgradeer bestaande pakkette..."
apt-get upgrade -y
log "Sisteem opgedateer."

# ─── STAP 2: BASIESE GEREEDSKAP ───────────────────────────────────────────────
head_msg "Stap 2: Basiese Ontwikkelingsgereedskap"
info "Installeer git, vim, curl, wget, build-essential..."
apt-get install -y \
    git \
    vim \
    curl \
    wget \
    build-essential \
    ca-certificates \
    gnupg \
    lsb-release \
    htop \
    tree \
    unzip \
    jq \
    net-tools \
    openssh-server

log "Basiese gereedskap geïnstalleer."

# Git konfigurasie
if [[ -n "$CURRENT_USER" && "$CURRENT_USER" != "root" ]]; then
    info "Git globale konfigurasie stel..."
    sudo -u "$CURRENT_USER" git config --global init.defaultBranch main
    sudo -u "$CURRENT_USER" git config --global core.autocrlf input
    log "Git gekonfigureer."
fi

# ─── STAP 3: PYTHON ───────────────────────────────────────────────────────────
head_msg "Stap 3: Python"
info "Installeer Python 3, pip, venv..."
apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev

# Maak 'python' alias na python3
if ! command -v python &>/dev/null; then
    update-alternatives --install /usr/bin/python python /usr/bin/python3 1
fi

PYTHON_VERSION=$(python3 --version 2>&1)
log "Python geïnstalleer: $PYTHON_VERSION"

# ─── STAP 4: NODE.JS / NPM ────────────────────────────────────────────────────
head_msg "Stap 4: Node.js / npm"

if command -v node &>/dev/null; then
    warn "Node.js reeds geïnstalleer: $(node --version)"
else
    info "Voeg NodeSource LTS (v22) repo by..."
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
    apt-get install -y nodejs
    log "Node.js geïnstalleer: $(node --version)"
    log "npm: $(npm --version)"
fi

# ─── STAP 5: DOCKER ───────────────────────────────────────────────────────────
head_msg "Stap 5: Docker"

if command -v docker &>/dev/null; then
    warn "Docker reeds geïnstalleer: $(docker --version)"
else
    info "Voeg Docker amptelike repo by..."

    # Verwyder ou weergawes
    apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

    # Voeg Docker GPG sleutel by
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
        | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    # Voeg Docker repo by
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
        https://download.docker.com/linux/ubuntu \
        $(lsb_release -cs) stable" \
        | tee /etc/apt/sources.list.d/docker.list > /dev/null

    apt-get update -qq
    apt-get install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin

    # Aktiveer Docker diens
    systemctl enable docker
    systemctl start docker

    log "Docker geïnstalleer: $(docker --version)"
fi

# Voeg gebruiker by docker groep
if [[ -n "$CURRENT_USER" && "$CURRENT_USER" != "root" ]]; then
    usermod -aG docker "$CURRENT_USER"
    log "Gebruiker '$CURRENT_USER' by docker groep gevoeg."
    warn "Meld af en weer aan vir docker groep toe te pas."
fi

# ─── STAP 6: ADDISIONELE NUTSMIDDELS ──────────────────────────────────────────
head_msg "Stap 6: Addisionele Nutsmiddels"
info "Installeer bykomende nutsmiddels..."
apt-get install -y \
    tmux \
    screen \
    rsync \
    ncdu \
    iotop \
    lsof \
    strace \
    nmap \
    fail2ban

log "Addisionele nutsmiddels geïnstalleer."

# Aktiveer fail2ban vir ekstra sekuriteit
systemctl enable fail2ban
systemctl start fail2ban
log "fail2ban aktiveer (beskerm teen brute-force aanvalle)."

# ─── OPSOMMING ────────────────────────────────────────────────────────────────
echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo -e "║    ${GREEN}Installasie Voltooi!${NC}                           ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""
echo "  Geïnstalleer:"
echo "  ✓ git        $(git --version 2>/dev/null | cut -d' ' -f3)"
echo "  ✓ python3    $(python3 --version 2>/dev/null | cut -d' ' -f2)"
command -v node &>/dev/null && echo "  ✓ node       $(node --version 2>/dev/null)"
command -v npm  &>/dev/null && echo "  ✓ npm        $(npm --version 2>/dev/null)"
command -v docker &>/dev/null && echo "  ✓ docker     $(docker --version 2>/dev/null | cut -d' ' -f3 | tr -d ',')"
echo ""
echo -e "  ${YELLOW}Herlaai jou sessie vir alle veranderinge toe te pas.${NC}"
echo ""
