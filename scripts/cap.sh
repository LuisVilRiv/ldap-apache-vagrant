#!/usr/bin/env bash
# Uso: scripts/cap.sh <NN-nombre> <host|dns|negocio|ldap> '<comando>'
set -uo pipefail
cd "$(dirname "$0")/.."
nombre=$1; maquina=$2; cmd=$3
mkdir -p capturas logs
set -a; source .secrets.env; set +a

if [[ $maquina == host ]]; then
  prompt=$'\e[1;32m'"$(whoami)@$(hostname -s)"$'\e[0m:\e[1;34m~/ldap-apache-vagrant\e[0m$ '
  salida=$(bash -c "$cmd" 2>&1)
else
  prompt=$'\e[1;32mvagrant@'"$maquina"$'\e[0m:\e[1;34m~\e[0m$ '
  salida=$(vagrant ssh "$maquina" -c "set -a; source /vagrant/.secrets.env; set +a; $cmd" -- -q 2>&1 | tr -d '\r')
fi

printf '%s%s\n%s\n' "$prompt" "$cmd" "$salida" > "logs/$nombre.ansi"
sed 's/\x1b\[[0-9;]*m//g' "logs/$nombre.ansi" > "logs/$nombre.log"
freeze -c full --execute "cat logs/$nombre.ansi" -o "capturas/$nombre.png" >/dev/null
printf '%s\n' "$salida"
echo "→ capturas/$nombre.png"
