# Gebruikersgids — Jorden se Ubuntu Rekenaar

## Inhoudsopgawe
1. [Vinnige Begin](#1-vinnige-begin)
2. [SSH Opstelling](#2-ssh-opstelling)
3. [Sagteware Installasie](#3-sagteware-installasie)
4. [Daaglikse Gebruik](#4-daaglikse-gebruik)
5. [Onderhoud](#5-onderhoud)
6. [Gewone Probleme](#6-gewone-probleme)

---

## 1. Vinnige Begin

### Die eenvoudigste manier om te begin:

```bash
# Kloon die repo op jou Ubuntu rekenaar
git clone https://github.com/irpage/jorden-ubuntu.git
cd jorden-ubuntu

# Stel alles op (SSH + sagteware)
sudo bash ssh/setup-ssh-server.sh
sudo bash scripts/install-software.sh
```

Dit is al! Jy is nou gereed.

---

## 2. SSH Opstelling

### 2.1 SSH Sleutels Genereer (op Windows)

**PowerShell:**
```powershell
# Genereer 'n nuwe Ed25519 sleutelpaar
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519" -C "windows-rekenaar"

# Wys jou publieke sleutel
type "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

**OF gebruik ons script (op Linux/WSL):**
```bash
bash ssh/generate-keys.sh
```

### 2.2 Publieke Sleutel na Ubuntu Kopieer

**Vanuit Windows PowerShell:**
```powershell
# Kopieer sleutel (terwyl wagwoord-stawing nog aan is)
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh jorden@192.168.2.62 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

**Vanuit Linux/Mac:**
```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub jorden@192.168.2.62
```

### 2.3 SSH Bediener Opstel

```bash
# Standaard (poort 22)
sudo bash ssh/setup-ssh-server.sh --port 22

# Nie-standaard (poort 2222, meer veilig)
sudo bash ssh/setup-ssh-server.sh --port 2222
```

### 2.4 Windows SSH Konfigurasie

Skep die lêer `C:\Users\[JOU_NAAM]\.ssh\config`:

```
Host jordan
    HostName 192.168.2.62
    User jorden
    Port 22
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
```

Dan kan jy verbind met net:
```powershell
ssh jordan
```

Sien ook: `ssh/windows-ssh-config.txt` vir meer opsies.

---

## 3. Sagteware Installasie

### Alles in een keer:

```bash
sudo bash scripts/install-software.sh
```

Dit installeer:
| Sagteware | Weergawe | Doel |
|-----------|----------|------|
| `git` | Nuutste | Weergawebeheer |
| `vim` | Nuutste | Teksredigeerder |
| `curl` / `wget` | Nuutste | Lêer aflaai |
| `build-essential` | Nuutste | C/C++ kompileer |
| `python3` | 3.x | Python programmering |
| `pip3` | Nuutste | Python pakkette |
| `node.js` | LTS v22 | JavaScript runtime |
| `npm` | Nuutste | Node.js pakkette |
| `Docker` | Nuutste | Containers |
| `docker compose` | Nuutste | Multi-container apps |
| `htop` | Nuutste | Sisteem monitor |
| `tmux` | Nuutste | Terminal multiplekser |
| `fail2ban` | Nuutste | Brute-force beskerming |

### Individuele installasies:

```bash
# Slegs Python
sudo apt install python3 python3-pip python3-venv

# Slegs Node.js
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo bash -
sudo apt install nodejs

# Slegs Docker
# (gebruik die script want dit stel repo ook op)
sudo bash scripts/install-software.sh
```

---

## 4. Daaglikse Gebruik

### 4.1 SSH Verbinding

```powershell
# Eenvoudig (as config lêer opgestel is)
ssh jordan

# Direk
ssh jorden@192.168.2.62

# Met spesifieke sleutel
ssh -i ~/.ssh/id_ed25519 jorden@192.168.2.62
```

### 4.2 Lêers Oordra

```powershell
# Stuur lêer na Ubuntu
scp lêer.txt jordan:~/

# Laai lêer van Ubuntu af
scp jordan:~/lêer.txt .

# Stuur hele gids
scp -r C:\Projects\ jordan:~/projects/

# SFTP (interaktief)
sftp jordan
```

### 4.3 Sisteem Status

```bash
bash scripts/status.sh
```

### 4.4 Docker Gebruik

```bash
# Wys lopende containers
docker ps

# Start 'n container
docker run -d -p 8080:80 --name my-app nginx

# Stop container
docker stop my-app

# Wys logs
docker logs my-app

# Docker Compose
docker compose up -d
docker compose down
```

### 4.5 Python Virtual Environments

```bash
# Skep virtual environment
python3 -m venv .venv

# Aktiveer
source .venv/bin/activate

# Installeer pakkette
pip install flask requests

# Deaktiveer
deactivate
```

---

## 5. Onderhoud

### 5.1 Weeklikse Opdatering

```bash
sudo bash scripts/update.sh
```

Of stel outomaties op (elke Sondag 03:00):
```bash
echo "0 3 * * 0 root /path/to/scripts/update.sh" | sudo tee -a /etc/cron.d/jordan-update
```

### 5.2 Scripts Wêreldwyd Beskikbaar Maak

```bash
sudo cp scripts/update.sh /usr/local/bin/sisteem-opdateer
sudo cp scripts/status.sh /usr/local/bin/sisteem-status
sudo chmod +x /usr/local/bin/sisteem-opdateer /usr/local/bin/sisteem-status

# Nou gebruik:
sisteem-status
sudo sisteem-opdateer
```

---

## 6. Gewone Probleme

### "Permission denied (publickey)"

```bash
# Kontroleer authorized_keys
cat ~/.ssh/authorized_keys

# Kontroleer regte
ls -la ~/.ssh/
# .ssh moet 700 wees
# authorized_keys moet 600 wees

# Regstel
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

### SSH Verbinding Word Geweier

```bash
# Kontroleer SSH diens
sudo systemctl status ssh

# Herlaai SSH
sudo systemctl restart ssh

# Kontroleer SSH konfigurasie
sudo sshd -t

# Kontroleer firewall
sudo ufw status
```

### Docker Toestemming Geweier

```bash
# Voeg jouself by docker groep
sudo usermod -aG docker $USER

# Meld af en weer aan, of:
newgrp docker

# Toets
docker ps
```

### Port 22 vs 2222

As jy na poort 2222 geskakel het:
```powershell
# Verbind met spesifieke poort
ssh -p 2222 jorden@192.168.2.62
```

Of in Windows config lêer:
```
Host jordan
    Port 2222
```

---

## Nuttige Skakels

- Ubuntu dokumentasie: https://ubuntu.com/server/docs
- Docker dokumentasie: https://docs.docker.com
- Node.js: https://nodejs.org
- Tailscale (VPN): https://tailscale.com
