# vpn.saikali.fr [![CD](https://github.com/rsaikali/vpn.saikali.fr/actions/workflows/cd.yml/badge.svg)](https://github.com/rsaikali/vpn.saikali.fr/actions/workflows/cd.yml)

WireGuard VPN on the homelab Pi. UDP :51820, direct entry (bypasses Nginx Proxy Manager).

## First deploy

```bash
cp .env.example .env
# edit .env: check SERVERURL, set PEERS
make up
```

## Firewall (Pi — run once)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh          # AVANT d'activer — évite le lock-out
sudo ufw allow 51820/udp
sudo ufw enable
sudo ufw status verbose
```

Router: forward UDP :51820 → Pi LAN IP.  
DNS: A record `vpn.saikali.fr` → public IP.

## Peer management

```bash
# Show QR code for a peer (scan with WireGuard mobile app)
make peer PEER=phone
make peer PEER=laptop

# Add a new peer: edit PEERS in .env, then:
make deploy
```

## CI/CD — GitHub Actions self-hosted runner (Pi — run once)

```bash
mkdir -p ~/actions-runner && cd ~/actions-runner
# Télécharger depuis : GitHub → repo Settings → Actions → Runners → New self-hosted runner
# Choisir : Linux / ARM64
# Suivre les instructions GitHub (configure.sh + install.sh)
sudo ./svc.sh install
sudo ./svc.sh start
```

Le workflow `.github/workflows/cd.yml` déploie automatiquement sur push `main`.

## Mise à jour image

L'image est épinglée par digest dans `compose.yaml`. Pour mettre à jour :

```bash
docker pull lscr.io/linuxserver/wireguard:latest
docker inspect lscr.io/linuxserver/wireguard:latest --format '{{index .RepoDigests 0}}'
# Mettre à jour le digest dans compose.yaml, committer, pusher
```

## Notes

- `config/` is gitignored — private keys never leave the Pi
- Existing peers are preserved when adding new ones
- `ALLOWEDIPS=0.0.0.0/0` routes all traffic through the VPN (full tunnel)
