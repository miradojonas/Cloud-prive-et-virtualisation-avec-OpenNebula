# Réseaux virtuels et validation

**Dernière mise à jour : 9 décembre 2026**

## 1. Vue d'ensemble

| ID | Réseau | Pilote | Bridge | Sous-réseau | État observé |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | Passerelle, Internet et DNS testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | Configuré ; tests finaux à refaire |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | VM8 ↔ bridge/nœud testé |

## 2. Lab-NAT — VNET 0

- Passerelle : 192.168.122.1/24.
- DNS déclaré : 8.8.8.8.
- Pool OpenNebula : 192.168.122.10–192.168.122.49.
- Bridge libvirt : virbr0.
- Réseau libvirt default : actif, persistant et en autostart après le redémarrage contrôlé du 9 décembre 2026.

Depuis Linux Mint, les tests vers 192.168.122.1, 8.8.8.8 et google.com ont réussi.

### Points à surveiller

Les journaux ont montré qu'un processus exécuté par oneadmin avait supprimé virbr0 avant sa recréation. L'adresse de passerelle a été restaurée et le réseau fonctionne, mais la cause de cette suppression n'est pas encore corrigée.

OpenNebula affiche 192.168.122.12 pour la NIC0 de VM8, alors qu'un bail DHCP 192.168.122.120 a été observé dans Mint. Cet écart doit être clarifié avant de figer l'adressage du rapport.

## 3. Lab-ISOLATED — VNET 1

- Bridge : virbr1.
- Réseau : 192.168.123.0/24.
- Passerelle déclarée : 192.168.123.1.
- Pool : 192.168.123.10–192.168.123.50.

La VM7 a précédemment utilisé 192.168.123.10. Elle est actuellement UNDEPLOYED afin de libérer les ressources ; sa définition, son disque et son snapshot doivent être conservés.

## 4. Lab-VLAN100 — VNET 2

Paramètres OpenNebula :
- VN_MAD = 802.1Q
- BRIDGE = onebr-vlan100
- BRIDGE_TYPE = linux
- PHYDEV = ens37
- VLAN_ID = 100
- réseau 10.100.100.0/24
- pool 10.100.100.10–10.100.100.50

Sur one-node :
- ens33 : interface de gestion 192.168.137.136/24. Ne pas la modifier.
- ens37 : seconde interface VMware Host-only, sans adresse IPv4.
- ens37.100 : sous-interface VLAN 802.1Q créée par OpenNebula.
- onebr-vlan100 : bridge créé par le pilote OpenNebula lors du déploiement de la VM.

### Configuration persistante mise en place

Deux unités systemd ont été configurées et activées sur one-node :

1. ens37-up.service : commande exécutée au démarrage pour mettre ens37 en état UP.
2. onebr-vlan100-address.service : service continu qui vérifie périodiquement l'existence de onebr-vlan100 et applique l'adresse 10.100.100.1/24 lorsque le bridge existe.

Le service de surveillance tourne en boucle et réapplique l'adresse si le bridge est recréé. Cette configuration a été activée ; un nouveau redémarrage complet après sa mise en place reste à effectuer pour vérifier le comportement de bout en bout.

### Test réalisé le 9 décembre 2026

VM8 Linux Mint :
- NIC0 Lab-NAT ; adresse déclarée dans OpenNebula : 192.168.122.12.
- NIC1 Lab-VLAN100 ; adresse déclarée : 10.100.100.10.
- Dans Mint, l'interface VLAN a été configurée avec 10.100.100.10/24, sans route par défaut.

Sur one-node, les observations précédentes ont montré onebr-vlan100 UP, ens37.100 UP et le port one-8-1 en forwarding sur le bridge.

Résultats :
- ping de one-node vers 10.100.100.10 : 4/4 reçus lors du test précédent ;
- ping de Mint vers 10.100.100.1 après activation du service systemd : 4/4 reçus ;
- ip -4 addr show dev onebr-vlan100 a confirmé 10.100.100.1/24.

### Portée exacte du résultat

Ce test valide la communication entre VM8 et le bridge/nœud KVM sur le segment VLAN configuré. Il **ne prouve pas** le transport des trames VLAN au-delà du nœud, vers une autre machine VMware, un commutateur physique ou un autre hyperviseur. Ne pas présenter ce test comme une validation d'un trunk externe.

## 5. Accès SSH à Linux Mint

Connexion testée depuis Windows en passant par one-node comme bastion :

~~~powershell
ssh -J mirado@192.168.137.136 mirado@10.100.100.10
~~~

La connexion a abouti à l'ouverture d'une session Linux Mint.

## 6. Commandes de contrôle non destructives

Sur one-node :

~~~bash
ip -br link
ip -d link show ens37.100
ip -br address show onebr-vlan100
bridge link show master onebr-vlan100
systemctl is-enabled ens37-up.service
systemctl is-enabled onebr-vlan100-address.service
systemctl status ens37-up.service --no-pager
systemctl status onebr-vlan100-address.service --no-pager
~~~

Sur one-front :

~~~bash
sudo -u oneadmin onevnet list
sudo -u oneadmin onevnet show 2
sudo -u oneadmin onevm show 8
~~~

## 7. Tests complémentaires avant remise

- [ ] Redémarrer one-node à un moment contrôlé, puis vérifier que ens37 passe automatiquement UP et que l'adresse 10.100.100.1 revient lorsque le bridge est créé.
- [ ] Identifier et corriger la cause qui a supprimé virbr0.
- [ ] Réconcilier l'adresse NAT .12 déclarée dans OpenNebula et le bail DHCP .120 observé dans Mint.
- [ ] Refaire un test Lab-ISOLATED documenté.
- [ ] Pour démontrer un trunk externe, disposer d'un chemin réseau qui transporte explicitement le VLAN 100 et vérifier les tags 802.1Q sur ce chemin.

Ne pas créer de VM supplémentaire sans vérifier la capacité : le dernier relevé indiquait 200/200 CPU et 3 Go/3,8 Go de RAM alloués.
