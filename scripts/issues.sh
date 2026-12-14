#!/usr/bin/env bash
set -euo pipefail
repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
num() { grep -o '[0-9]*$'; }
padre=$(gh issue create -t "Práctica LDAP: OpenLDAP + Apache" -b "Seguimiento de la práctica completa." | num)
sub() {
  local n id
  n=$(gh issue create -t "$1" -b "$2" | num)
  id=$(gh api "repos/$repo/issues/$n" --jq .id)
  gh api -X POST "repos/$repo/issues/$padre/sub_issues" -F sub_issue_id="$id" >/dev/null
  echo "#$n  $1"
}
echo "#$padre  (principal)"
sub "4.1 Infraestructura con Vagrant"          "Vagrantfile con dns, negocio y ldap"
sub "4.2 Instalación base de OpenLDAP"         "slapd, ldap-utils, dpkg-reconfigure"
sub "4.3 DIT: unidades organizativas y grupo"  "LDIF de OUs y webusers"
sub "4.4 Usuarios y autenticación LDAP"        "usuarios.ldif, slappasswd, ldapwhoami"
sub "4.5 Integración Apache con LDAP"          "ldap-reader, ldap-auth.conf, pruebas curl"
sub "5 Documentación y capturas"               "DOCUMENTACION_INTEGRACION.md"
