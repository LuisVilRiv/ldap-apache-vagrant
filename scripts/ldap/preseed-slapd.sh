#!/usr/bin/env bash
# Respuestas del asistente de slapd (equivalente a contestar dpkg-reconfigure)
set -euo pipefail
set -a; source /vagrant/.secrets.env; set +a
debconf-set-selections <<C
slapd slapd/no_configuration boolean false
slapd slapd/domain string luis.test
slapd shared/organization string Empresa S.A.
slapd slapd/password1 password ${LDAP_ADMIN_PW}
slapd slapd/password2 password ${LDAP_ADMIN_PW}
slapd slapd/internal/adminpw password ${LDAP_ADMIN_PW}
slapd slapd/internal/generated_adminpw password ${LDAP_ADMIN_PW}
slapd slapd/purge_database boolean false
slapd slapd/move_old_database boolean true
C
