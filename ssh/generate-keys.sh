#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════════
# SSH Sleutelpaar Genereer Script
# Gebruik op jou Windows of Linux masjien om 'n SSH sleutelpaar te skep
# Gebruik: bash generate-keys.sh [sleutel-naam]
# ═══════════════════════════════════════════════════════════════════════════════
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

KEY_NAME="${1:-id_ed25519}"
KEY_PATH="$HOME/.ssh/$KEY_NAME"

echo ""
echo "═══════════════════════════════════════════════════"
echo "  SSH Sleutelpaar Generator"
echo "═══════════════════════════════════════════════════"
echo ""

# ─── SKEP .ssh GIDS ───────────────────────────────────────────────────────────
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

# ─── KONTROLEER OF SLEUTEL REEDS BESTAAN ─────────────────────────────────────
if [[ -f "$KEY_PATH" ]]; then
    echo -e "${YELLOW}[!]${NC} Sleutel $KEY_PATH bestaan reeds."
    read -r -p "    Wil jy 'n nuwe sleutel genereer? [j/N] " antwoord
    if [[ ! "$antwoord" =~ ^[Jj]$ ]]; then
        echo "Geannuleer."
        exit 0
    fi
fi

# ─── GENEREER SLEUTEL ─────────────────────────────────────────────────────────
echo -e "${BLUE}[→]${NC} Genereer Ed25519 SSH sleutelpaar..."
echo ""
read -r -p "    Voer 'n wagfrase in (laat leeg vir geen wagfrase): " PASSPHRASE

ssh-keygen -t ed25519 -f "$KEY_PATH" -N "$PASSPHRASE" -C "$(whoami)@$(hostname)-$(date +%Y%m%d)"

chmod 600 "$KEY_PATH"
chmod 644 "${KEY_PATH}.pub"

echo ""
echo -e "${GREEN}[✓]${NC} Sleutelpaar gegenereer!"
echo ""
echo "  Privaat sleutel: $KEY_PATH"
echo "  Publieke sleutel: ${KEY_PATH}.pub"
echo ""

# ─── WOON PUBLIEKE SLEUTEL ────────────────────────────────────────────────────
echo "═══════════════════════════════════════════════════"
echo "  Jou Publieke Sleutel (kopieer hierdie):"
echo "═══════════════════════════════════════════════════"
cat "${KEY_PATH}.pub"
echo ""
echo "═══════════════════════════════════════════════════"
echo ""

# ─── INSTRUKSIES ──────────────────────────────────────────────────────────────
echo -e "${YELLOW}Volgende stappe om SSH sleutel by Ubuntu te voeg:${NC}"
echo ""
echo "  Opsie 1 - Outomaties (as wagwoord-stawing nog aan is):"
echo "    ssh-copy-id -i ${KEY_PATH}.pub jorden@192.168.2.62"
echo ""
echo "  Opsie 2 - Handmatig:"
echo "    1. Kopieer die publieke sleutel hierbo"
echo "    2. SSH in met wagwoord: ssh -o PasswordAuthentication=yes jorden@192.168.2.62"
echo "    3. Voer uit: echo 'PLAK_SLEUTEL_HIER' >> ~/.ssh/authorized_keys"
echo ""
echo "  Na sleutel toegevoeg is, toets:"
echo "    ssh -i $KEY_PATH jorden@192.168.2.62"
echo ""
