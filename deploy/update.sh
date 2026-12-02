#!/usr/bin/env bash
# Atualiza o site a partir do SEU computador (sem reinstalar nada).
# Uso: bash deploy/update.sh usuario@IP-ou-dominio [caminho/da/chave.pem]
set -euo pipefail
TARGET="${1:?Informe usuario@host, ex.: ubuntu@203.0.113.10}"
KEY="${2:-}"
SSH_OPTS=(); [[ -n "$KEY" ]] && SSH_OPTS=(-i "$KEY")
HERE="$(cd "$(dirname "$0")/.." && pwd)"
scp "${SSH_OPTS[@]}" "$HERE/site/index.html" "$TARGET:/tmp/cloudario-index.html"
ssh "${SSH_OPTS[@]}" "$TARGET" 'sudo install -m 644 /tmp/cloudario-index.html /var/www/cloudario/index.html && rm /tmp/cloudario-index.html'
echo "Site atualizado."
