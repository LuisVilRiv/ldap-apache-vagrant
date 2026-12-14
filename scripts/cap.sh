#!/usr/bin/env bash
# Uso: scripts/cap.sh <NN-nombre> <host|dns|negocio|ldap> '<comando>'
set -uo pipefail
cd "$(dirname "$0")/.."
nombre=$1; maquina=$2; cmd=$3
mkdir -p capturas logs
set -a; source .secrets.env; set +a

if [[ $maquina == host ]]; then
  titulo="$(whoami)@$(hostname -s): ~/ldap-apache-vagrant"
  prompt=$'\e[1;32m'"$(whoami)@$(hostname -s)"$'\e[0m:\e[1;34m~/ldap-apache-vagrant\e[0m$ '
  salida=$(bash -c "$cmd" 2>&1); rc=$?
else
  titulo="vagrant@$maquina: ~"
  prompt=$'\e[1;32mvagrant@'"$maquina"$'\e[0m:\e[1;34m~\e[0m$ '
  salida=$(ssh -n -F .ssh-config -o ConnectTimeout=15 "$maquina" \
    "set -a; source /vagrant/.secrets.env; set +a; $cmd" 2>&1 | tr -d '\r'; exit "${PIPESTATUS[0]}"); rc=$?
  if (( rc == 255 )); then
    echo "ERROR SSH con '$maquina': ¿VMs levantadas y .ssh-config actualizado?"; echo "$salida"; exit 1
  fi
fi

printf '%s%s\n%s\n' "$prompt" "$cmd" "$salida" > "logs/$nombre.ansi"
sed 's/\x1b\[[0-9;]*m//g' "logs/$nombre.ansi" > "logs/$nombre.log"
python3 scripts/ansi2png.py "logs/$nombre.ansi" "capturas/$nombre.png" "$titulo" \
  || { echo "ERROR: falló ansi2png.py"; exit 1; }
printf '%s\n' "$salida"
echo "→ capturas/$nombre.png (código de salida del comando: $rc)"
