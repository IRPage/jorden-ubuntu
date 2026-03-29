# Jorden Ubuntu

Opstelling en outomering scripts vir Jorden se Ubuntu rekenaar.

## Vinnige Begin

```bash
# Kloon repo op Ubuntu
git clone https://github.com/irpage/jorden-ubuntu.git
cd jorden-ubuntu

# Maak scripts uitvoerbaar
chmod +x ssh/*.sh scripts/*.sh

# 1. Stel SSH op
sudo bash ssh/setup-ssh-server.sh

# 2. Installeer sagteware
sudo bash scripts/install-software.sh
```

## Lêerstruktuur

```
├── ssh/
│   ├── setup-ssh-server.sh     # SSH bediener opstel + UFW firewall
│   ├── sshd_config             # Geharde SSH konfigurasie
│   ├── generate-keys.sh        # SSH sleutelpaar genereer
│   └── windows-ssh-config.txt  # Windows SSH client gids
│
├── scripts/
│   ├── install-software.sh     # Installeer git, Docker, Node.js, Python
│   ├── update.sh               # Sisteem + Docker + npm opdateer
│   └── status.sh               # Sisteem status dashbord
│
└── docs/
    └── GEBRUIK.md              # Volledige Afrikaans gebruikersgids
```

## Scripts

| Script | Gebruik | Beskrywing |
|--------|---------|------------|
| `ssh/setup-ssh-server.sh` | `sudo bash ssh/setup-ssh-server.sh [--port 2222]` | SSH bediener opstel |
| `ssh/generate-keys.sh` | `bash ssh/generate-keys.sh` | Nuwe SSH sleutelpaar |
| `scripts/install-software.sh` | `sudo bash scripts/install-software.sh` | Alle sagteware installeer |
| `scripts/update.sh` | `sudo bash scripts/update.sh` | Sisteem opdateer |
| `scripts/status.sh` | `bash scripts/status.sh` | Sisteem status wys |

## Verbinding Vanaf Windows

```powershell
# Direk
ssh jorden@192.168.2.62

# Met konfigurasie (sien ssh/windows-ssh-config.txt)
ssh jordan
```

## Sien Ook

- [Volledige Gebruikersgids](docs/GEBRUIK.md)
- [Windows SSH Konfigurasie](ssh/windows-ssh-config.txt)
