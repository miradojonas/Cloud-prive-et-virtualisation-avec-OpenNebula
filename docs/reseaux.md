# Réseaux virtuels et validation

## 1. Vue d'ensemble

| ID | Réseau | Pilote | Bridge | Sous-réseau | État observé |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | NAT et Internet testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | VNET READY |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | VM8 ↔ nœud testé |

## 2. Lab-NAT — VNET 0

- Passerelle : `192.168.122.1/24`.
- DNS déclaré : `8.8.8.8`.
- Pool OpenNebula : `192.168.122.10–192.168.122.49`.
- Bridge libvirt : `virbr0`.
- Réseau libvirt `default` marqué autostart.

Depuis Linux Mint, les tests suivants ont réussi :
- ping de la passerelle `192.168.122.1` ;
- ping de `8.8.8.8` ;
- ping de `google.com`, confirmant la résolution DNS.

### Point de vigilance

Pendant le dépannage, `virbr0` a été supprimé puis recréé. L'adresse `192.168.122.1/24` a été restaurée manuellement et le NAT fonctionne actuellement. Le démarrage automatique du réseau libvirt est activé, mais cela ne suffit pas à prouver que le bridge et son adresse survivront à tout redémarrage si un autre processus les supprime. La cause de cette suppression reste à corriger.

Une incohérence d'adressage doit également être vérifiée : OpenNebula affiche `192.168.122.12` pour la NIC0 de VM8, alors que le client Mint a reçu `192.168.122.120` par DHCP.

## 3. Lab-ISOLATED — VNET 1

- Bridge : `virbr1`.
- Réseau : `192.168.123.0/24`.
- Passerelle déclarée : `192.168.123.1`.
- Pool : `192.168.123.10–192.168.123.50`.

La VM7 a précédemment utilisé `192.168.123.10`. La VM7 est actuellement UNDEPLOYED afin de libérer les ressources, et doit être conservée.

## 4. Lab-VLAN100 — VNET 2

Paramètres OpenNebula :
- `VN_MAD="802.1Q"`
- `BRIDGE="onebr-vlan100"`
- `BRIDGE_TYPE="linux"`
- `PHYDEV="ens37"`
- `VLAN_ID="100"`
- réseau `10.100.100.0/24`
- pool `10.100.100.10–10.100.100.50`

Sur one-node :
- `ens33` est l'interface de gestion (`192.168.137.136/24`) : ne pas la modifier.
- `ens37` est la seconde interface VMware Host-only utilisée comme interface physique du VLAN.
- `ens37.100` est la sous-interface 802.1Q.
- `onebr-vlan100` est le bridge OpenNebula.

### Test réalisé le 9 décembre 2026

VM8 Linux Mint possède :
- NIC0 Lab-NAT, adresse déclarée par OpenNebula `192.168.122.12` ;
- NIC1 Lab-VLAN100, adresse déclarée `10.100.100.10`.

Dans Linux Mint, l'interface VLAN a été configurée en adresse statique `10.100.100.10/24`, sans route par défaut. Sur one-node, les observations ont montré :
- `onebr-vlan100` UP ;
- `ens37.100@ens37` UP ;
- `one-8-1` UP ;
- `ens37.100` et `one-8-1` en état `forwarding` sur `onebr-vlan100`.

Le ping de one-node vers `10.100.100.10` a réussi (4/4). Le ping de Mint vers `10.100.100.1` a également réussi (4/4).

Pour ce test, l'adresse `10.100.100.1/24` a été ajoutée manuellement au bridge `onebr-vlan100`. Cette adresse est temporaire et sa persistance n'est pas configurée.

### Portée exacte du résultat

Ce test valide la communication entre la VM8 et le bridge/nœud KVM sur le segment VLAN configuré. Il **ne prouve pas** le transport des trames VLAN au-delà du nœud, vers une autre machine VMware, un commutateur physique ou un autre hyperviseur. Le réseau VMware Host-only n'est pas à présenter comme un trunk physique validé.

## 5. Accès SSH à Linux Mint

L'accès SSH à Mint a été testé depuis Windows en passant par one-node comme bastion :

```powershell
ssh -J mirado@192.168.137.136 mirado@10.100.100.10
```

La connexion a abouti à l'ouverture d'une session sur Linux Mint.

## 6. Commandes de contrôle non destructives

Sur one-node :

```bash
ip -br link
ip -d link show ens37.100
ip -br address show onebr-vlan100
bridge link show master onebr-vlan100
```

Sur one-front :

```bash
sudo -u oneadmin onevnet list
sudo -u oneadmin onevnet show 2
sudo -u oneadmin onevm show 8
```

## 7. Tests complémentaires avant remise

- [ ] Vérifier la persistance de `virbr0` et de `192.168.122.1/24` après redémarrage contrôlé.
- [ ] Identifier et corriger la cause qui a supprimé `virbr0`.
- [ ] Réconcilier l'adresse NIC NAT .12 déclarée dans OpenNebula et l'adresse DHCP .120 observée dans Mint.
- [ ] Tester l'isolation entre Lab-NAT, Lab-ISOLATED et Lab-VLAN100 avec une VM de test indépendante, si les ressources le permettent.
- [ ] Pour démontrer un trunk externe, disposer d'un chemin réseau qui transporte explicitement le VLAN 100 et vérifier les tags 802.1Q sur ce chemin.

Ne pas créer de VM supplémentaire sans vérifier la capacité : le dernier relevé indiquait 200/200 CPU et 3 Go/3,8 Go de RAM alloués.
