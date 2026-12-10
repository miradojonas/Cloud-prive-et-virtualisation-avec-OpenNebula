# Guide d'installation et de déploiement

Ce document décrit l'ordre de mise en place du laboratoire P03. Il sert de procédure reproductible ; ne pas exécuter toutes les commandes à l'aveugle sur une infrastructure déjà configurée.

## 1. Préparer VMware

Deux machines Ubuntu Server 24.04 sont utilisées :

| VM | Rôle | Ressources actuelles |
|---|---|---|
| one-front | Front-end OpenNebula | 2 Go RAM |
| one-node | Hyperviseur KVM | 4 Go RAM, 2 vCPU |

Réseaux VMware :
- VMnet8 NAT : 192.168.137.0/24, passerelle 192.168.137.2.
- VMnet1 Host-only : interface secondaire réservée aux expérimentations VLAN.

Conserver les allocations actuelles. Ne pas augmenter les ressources VMware.

## 2. Vérifier l'adressage

- one-front : 192.168.137.135/24.
- one-node : 192.168.137.136/24.

Avant toute modification réseau :
```bash
ip -br address
ip route
sudo netplan get
```

Sur one-node, `ens33` est l'interface de gestion. Ne pas la modifier pendant les expérimentations VLAN.

## 3. Front-end OpenNebula

Le laboratoire utilise OpenNebula 7.2 et FireEdge sous Ubuntu Server 24.04. Utiliser le dépôt officiel correspondant à Ubuntu Noble et la documentation de version 7.2 : https://docs.opennebula.io/7.2/

Composants présents : OpenNebula (oned), FireEdge et OpenSSH Server.
- FireEdge : http://192.168.137.135:2616
- Service OpenNebula : TCP 2633

Contrôles :
```bash
systemctl list-units '*one*'
sudo -u oneadmin oneuser show 0
```

## 4. Nœud KVM

Composants présents sur one-node :
- qemu-kvm
- libvirt-daemon-system
- libvirt-clients
- bridge-utils
- virtinst
- qemu-system-x86
- qemu-utils
- opennebula-node-kvm

Contrôles :
```bash
sudo systemctl status libvirtd
virsh -c qemu:///system list --all
lsmod | grep kvm
```

Documentation : https://docs.opennebula.io/7.2/installation_and_configuration/hosts_and_clusters/hosts/kvm/

## 5. SSH et enregistrement de l'hôte

Depuis one-front :
```bash
getent hosts one-node.lab
sudo -u oneadmin ssh oneadmin@one-node.lab hostname
```

Ne jamais publier de clé privée, mot de passe ou fichier d'authentification dans Git.

Uniquement si l'hôte n'existe pas déjà :
```bash
sudo -u oneadmin onehost create 192.168.137.136 -i kvm -v kvm
sudo -u oneadmin onehost list
sudo -u oneadmin onecluster show 0
```

Ne pas recréer un hôte ou un cluster existant.

## 6. Datastores

| ID | Nom | Type |
|---:|---|---|
| 0 | system | SYSTEM |
| 1 | default | IMAGE |
| 2 | files | FILES |

```bash
sudo -u oneadmin onedatastore list
sudo -u oneadmin onedatastore show 0
sudo -u oneadmin onedatastore show 1
sudo -u oneadmin onedatastore show 2
```

Ne jamais supprimer ni reformater un datastore pour résoudre un problème de capacité sans diagnostic et sauvegarde.

## 7. Réseaux, images et VM

```bash
sudo -u oneadmin onevnet list
sudo -u oneadmin oneimage list
sudo -u oneadmin onetemplate list
sudo -u oneadmin onevm list
```

Les IDs OpenNebula sont propres à chaque installation. Les fichiers `templates/` sont des exemples et ne doivent pas être importés sans adaptation.

## 8. Services systemd VLAN du laboratoire

Sur one-node, deux services ont été créés et activés :

- `ens37-up.service` : met l'interface secondaire `ens37` en état UP et applique `192.168.100.10/24` au démarrage.
- `onebr-vlan100-address.service` : vérifie périodiquement la présence du bridge `onebr-vlan100` et lui attribue `10.100.100.1/24` lorsqu'il existe.
- `/etc/sysctl.d/99-opennebula-routing.conf` : conserve `net.ipv4.ip_forward=1` pour le routage Windows ↔ VLAN.
- NetworkManager sur Mint conserve la route vers `192.168.100.0/24` via `10.100.100.1` ; Windows conserve la route vers `10.100.100.0/24` via `192.168.100.10` avec `route -p`.

Après arrêt complet puis redémarrage du PC le 10 décembre 2026 :
- `ens37-up.service` était `active (exited)` avec exécution réussie ;
- `onebr-vlan100-address.service` était `active (running)` ;
- `ens37` était UP ;
- VM8 a redémarré et le ping VLAN vers `10.100.100.1` a réussi (4/4).

Contrôle :
```bash
sudo systemctl is-enabled ens37-up.service
sudo systemctl status ens37-up.service --no-pager
sudo systemctl is-enabled onebr-vlan100-address.service
sudo systemctl status onebr-vlan100-address.service --no-pager
ip -4 addr show dev onebr-vlan100
```

Ces unités sont propres à ce laboratoire et dépendent du nom de l'interface `ens37`, du VLAN 100 et du bridge OpenNebula. Les adapter dans un autre environnement. Le service d'adressage surveille le bridge en continu. Les routes persistantes Windows/Mint ont été enregistrées le 10 décembre 2026 ; leur restauration après le prochain redémarrage doit encore être vérifiée. Voir [Accès Windows et persistance du routage VLAN 100](persistance-reseau.md).

## 9. Documentation officielle

- OpenNebula 7.2 : https://docs.opennebula.io/7.2/
- Installation : https://docs.opennebula.io/7.2/software/installation/
- Hôtes KVM : https://docs.opennebula.io/7.2/installation_and_configuration/hosts_and_clusters/hosts/kvm/
- Gestion réseau : https://docs.opennebula.io/7.2/management_and_operations/network_management/

**Précaution :** ce document est une procédure, pas un script à exécuter intégralement. Toute création, suppression, redémarrage ou modification réseau doit être précédée d'un contrôle de l'état réel.
