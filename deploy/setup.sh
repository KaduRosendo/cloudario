#!/usr/bin/env bash
# Instala o Cloudário numa VM Ubuntu/Debian com nginx e, opcionalmente, HTTPS (Let's Encrypt).
#
# Uso (na VM, dentro da pasta cloudario-deploy):
#   sudo bash deploy/setup.sh                          # só HTTP, acesso pelo IP
#   sudo bash deploy/setup.sh seudominio.com.br voce@email.com   # com domínio + HTTPS
#
# Pode rodar de novo quantas vezes quiser (é idempotente).
set -euo pipefail

DOMAIN="${1:-}"
EMAIL="${2:-}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"

if [[ $EUID -ne 0 ]]; then echo "Rode com sudo."; exit 1; fi
if [[ ! -f "$HERE/site/index.html" ]]; then echo "Não achei site/index.html em $HERE"; exit 1; fi
if [[ -n "$DOMAIN" && -z "$EMAIL" ]]; then echo "Informe também o e-mail (usado pelo Let's Encrypt)."; exit 1; fi

echo "==> Instalando nginx"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx

echo "==> Publicando o site"
install -d -m 755 /var/www/cloudario
install -m 644 "$HERE/site/index.html" /var/www/cloudario/index.html

echo "==> Configurando o nginx"
NAMES="_"
if [[ -n "$DOMAIN" ]]; then NAMES="$DOMAIN www.$DOMAIN"; fi
sed "s/__DOMAIN__/$NAMES/" "$HERE/deploy/nginx-cloudario.conf" > /etc/nginx/sites-available/cloudario
# VMs sem IPv6 habilitado não aceitam "listen [::]"
if [[ ! -e /proc/net/if_inet6 ]]; then sed -i '/listen \[::\]/d' /etc/nginx/sites-available/cloudario; fi
ln -sf /etc/nginx/sites-available/cloudario /etc/nginx/sites-enabled/cloudario
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable --now nginx
systemctl reload nginx

# Firewall do sistema (se o ufw existir). O firewall da nuvem (security group/NSG) também precisa liberar 80 e 443.
if command -v ufw >/dev/null 2>&1; then
  ufw allow OpenSSH >/dev/null || true
  ufw allow 'Nginx Full' >/dev/null || true
fi

if [[ -n "$DOMAIN" ]]; then
  echo "==> Conferindo o DNS de $DOMAIN"
  MYIP="$(curl -fsS https://api.ipify.org || true)"
  DNSIP="$(getent ahostsv4 "$DOMAIN" | awk 'NR==1{print $1}' || true)"
  echo "    IP desta VM: ${MYIP:-desconhecido} | DNS aponta para: ${DNSIP:-nada ainda}"
  if [[ -n "$MYIP" && "$MYIP" != "$DNSIP" ]]; then
    echo "!!  O domínio ainda não aponta para esta VM. Crie o registro A e rode o script de novo depois que propagar."
    exit 2
  fi
  echo "==> Emitindo certificado HTTPS (Let's Encrypt)"
  apt-get install -y certbot python3-certbot-nginx
  certbot --nginx --non-interactive --agree-tos -m "$EMAIL" \
    -d "$DOMAIN" -d "www.$DOMAIN" --redirect
  echo "    A renovação automática já fica agendada pelo certbot (systemctl list-timers | grep certbot)."
fi

echo
echo "Pronto! Acesse: ${DOMAIN:+https://$DOMAIN}${DOMAIN:-http://<IP-da-VM>}"
