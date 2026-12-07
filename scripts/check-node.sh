#!/usr/bin/env bash
# Contrôles en lecture seule pour le nœud KVM.
# Usage : bash scripts/check-node.sh
set -u

echo "=== Hôte ==="
hostname -f 2>/dev/null || hostname
date -Is

echo "=== Ressources ==="
free -h
df -h

echo "=== Réseau ==="
ip -br address
ip route

echo "=== Interfaces VLAN et bridges ==="
ip -d link show type vlan 2>/dev/null || true
bridge link 2>/dev/null || true

echo "=== Virtualisation ==="
systemctl --no-pager status libvirtd 2>/dev/null || true
virsh -c qemu:///system list --all 2>/dev/null || true

echo "=== Module 802.1Q ==="
lsmod | grep 8021q || echo "Module 8021q non chargé (à vérifier selon les tests prévus)."
