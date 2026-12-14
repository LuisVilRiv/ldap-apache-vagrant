#!/usr/bin/env bash
# Uso: scripts/sync.sh [dns|negocio|ldap ...]   (sin argumentos: las tres)
set -euo pipefail
cd "$(dirname "$0")/.."
for m in ${@:-negocio ldap}; do
  rsync -az --delete --exclude .git/ --exclude .vagrant/ --exclude capturas/ --exclude logs/ \
    -e "ssh -F .ssh-config" ./ "$m":/vagrant/
  echo "sincronizado → $m:/vagrant"
done
