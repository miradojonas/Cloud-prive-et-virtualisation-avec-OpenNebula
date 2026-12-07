#!/usr/bin/env bash
# Contrôles en lecture seule pour le Front-end OpenNebula.
# Usage : bash scripts/check-front.sh
set -u

echo "=== Hôte ==="
hostname -f 2>/dev/null || hostname
date -Is

echo "=== Réseau ==="
ip -br address
ip route

echo "=== Services OpenNebula (aperçu) ==="
systemctl --no-pager --type=service | grep -Ei 'opennebula|one.*fireedge|fireedge' || true

if command -v onehost >/dev/null 2>&1; then
  echo "=== Hôtes ==="
  sudo -u oneadmin onehost list
  echo "=== Machines virtuelles ==="
  sudo -u oneadmin onevm list
  echo "=== Réseaux virtuels ==="
  sudo -u oneadmin onevnet list
  echo "=== Datastores ==="
  sudo -u oneadmin onedatastore list
else
  echo "Commandes OpenNebula non trouvées dans le PATH."
fi
