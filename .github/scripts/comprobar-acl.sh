#!/usr/bin/env bash
# Falla si una configuración aplica en las líneas VTY una ACL que no define.
set -euo pipefail
fallo=0
while IFS= read -r archivo; do
  while IFS= read -r acl; do
    [ -n "$acl" ] || continue
    if ! tr -d '\r' < "$archivo" | grep -qE "^(ip access-list (standard|extended) $acl *|access-list $acl .*)$"; then
      echo "$archivo: aplica la ACL $acl pero no la define"
      fallo=1
    fi
  done < <(tr -d '\r' < "$archivo" | sed -nE 's/^ *access-class ([^ ]+) .*/\1/p' | sort -u)
done < <(find "${1:-Configs}" -type f -name '*.txt' | sort)
[ "$fallo" -eq 0 ] && echo "Todas las ACL aplicadas en VTY están definidas."
exit "$fallo"
