# Réseaux virtuels et validation

**Dernière validation : 10 décembre 2026 — après arrêt complet puis redémarrage du PC.**

## 1. Vue d'ensemble

| ID | Réseau | Pilote | Bridge | Sous-réseau | Résultat |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | Passerelle, Internet et DNS testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | Configuré ; test final à documenter |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | Ping Mint ↔ bridge et accès IP depuis Windows validés |

## 2. Lab-NAT — VNET 0

- Passerelle : `192.168.122.1/24`.
- DNS déclaré : `8.8.8.8`.
- Pool OpenNebula : `192.168.122.10–192.168.122.49`.
- Bridge : `virbr0`.
- Réseau libvirt `default` : actif, persistant et en autostart après redémarrage contrôlé.

Après le redémarrage complet, Mint a réussi les tests suivants :
```bash
ping -c 4 192.168.122.1
ping -c 4 8.8.8.8
ping -c 4 google.com
```
Chaque test a reçu 4/4 réponses.

### Réserves

Les journaux ont montré qu'un processus exécuté par `oneadmin` avait supprimé `virbr0` avant sa recréation. Le réseau fonctionne actuellement, mais la cause de la suppression n'est pas identifiée.

Autre écart à clarifier : OpenNebula affiche `192.168.122.12` pour la NIC NAT de VM8, tandis que Mint a reçu le bail DHCP `192.168.122.120`. Les tests de connectivité prouvent que le NAT fonctionne, mais ne résolvent pas cette différence d'adressage.

## 3. Lab-ISOLATED — VNET 1

- Bridge : `virbr1`.
- Réseau : `192.168.123.0/24`.
- Passerelle déclarée : `192.168.123.1`.
- Pool : `192.168.123.10–192.168.123.50`.

VM7 a précédemment utilisé `192.168.123.10`. Elle est actuellement UNDEPLOYED pour libérer les ressources ; sa définition, son disque et son snapshot doivent être conservés. Le test final d'isolation n'est pas consigné dans cette version.

## 4. Lab-VLAN100 — VNET 2

Paramètres OpenNebula :
- `VN_MAD = "802.1Q"`
- `BRIDGE = "onebr-vlan100"`
- `BRIDGE_TYPE = "linux"`
- `PHYDEV = "ens37"`
- `VLAN_ID = "100"`
- réseau `10.100.100.0/24`
- pool `10.100.100.10–10.100.100.50`

Sur one-node :
- `ens33` : interface de gestion `192.168.137.136/24`. Ne pas la modifier.
- `ens37` : seconde interface VMware VMnet1 Host-only, avec `192.168.100.10/24` pour le réseau d'accès depuis Windows.
- `ens37.100` : sous-interface VLAN 802.1Q créée par OpenNebula.
- `onebr-vlan100` : bridge créé dynamiquement par le pilote OpenNebula lors du déploiement de la VM.

### Services systemd persistants

Deux unités sont configurées et activées sur one-node :

1. `ens37-up.service` met `ens37` en état UP au démarrage.
2. `onebr-vlan100-address.service` surveille périodiquement l'existence de `onebr-vlan100` et applique `10.100.100.1/24` lorsque le bridge existe.

Après arrêt complet puis redémarrage du PC, les états suivants ont été confirmés :
- `ens37-up.service` : `active (exited)`, exécution réussie ;
- `onebr-vlan100-address.service` : `active (running)` ;
- `ens37` : UP.

Le service de surveillance tourne en continu et réapplique l'adresse lorsque le bridge est présent.

### Validation du 10 décembre 2026

VM8 Linux Mint :
- NIC NAT : bail observé `192.168.122.120/24` ;
- NIC VLAN : `10.100.100.10/24` sur `enp4s0`.

Sur le bridge KVM :
- `onebr-vlan100` : `10.100.100.1/24`.

Résultat :
```bash
ping -c 4 10.100.100.1
# 4 paquets reçus, 0 % de perte
```

Le test confirme la communication VM Mint ↔ bridge/nœud KVM sur VLAN 100 après redémarrage complet. Il **ne prouve pas** le transport des trames VLAN au-delà du nœud, vers un commutateur physique, une autre machine VMware ou un autre hyperviseur.

### Accès depuis le PC Windows — 10 décembre 2026

Le réseau VMware VMnet1 est configuré en Host-only sur `192.168.100.0/24`. L'adaptateur VMnet1 de Windows utilise `192.168.100.2`. Sur `one-node`, `ens37` utilise `192.168.100.10/24`. Le transfert IPv4 est activé (`net.ipv4.ip_forward=1`).

Les tests PowerShell suivants ont réussi, chacun avec 4/4 réponses et 0 % de perte :

| Destination | Rôle | Résultat |
|---|---|---|
| `192.168.100.10` | one-node / VMnet1 | 4/4 |
| `10.100.100.1` | Passerelle du bridge VLAN | 4/4 |
| `10.100.100.10` | VM Linux Mint | 4/4 |

Le chemin Windows → Mint est routé par `one-node`. La route Windows `10.100.100.0/24 via 192.168.100.10` est enregistrée avec `route -p`. Sur Mint, la route `192.168.100.0/24 via 10.100.100.1` est enregistrée dans le profil NetworkManager `VLAN100`. Ces routes viennent d'être configurées comme persistantes ; leur restauration après un redémarrage ultérieur reste à vérifier.

### Observation des trames 802.1Q

Une capture exécutée sur `one-node` avec `sudo tcpdump -eni ens37 'vlan 100'` a affiché des trames Ethernet avec `ethertype 802.1Q (0x8100)` et `vlan 100`. Cela confirme la présence de trames taguées VLAN 100 sur `ens37`.

**Limite de preuve :** aucune capture n'a été réalisée sur l'adaptateur VMnet1 de Windows (Wireshark n'était pas installé). Les pings Windows démontrent un accès IP routé, pas la réception de trames 802.1Q brutes par Windows. Le trunk jusqu'à l'adaptateur Windows reste donc non démontré.

### Connexion SSH

Depuis Windows, via one-node comme bastion :
```powershell
ssh -J mirado@192.168.137.136 mirado@192.168.122.120
```
La connexion SSH à Mint via l'adresse NAT a été testée.

## 5. Commandes de contrôle non destructives

Sur one-node :
```bash
ip -br link
ip -d link show ens37.100
ip -br address show onebr-vlan100
bridge link show master onebr-vlan100
systemctl status ens37-up.service --no-pager
systemctl status onebr-vlan100-address.service --no-pager
```

Sur one-front :
```bash
sudo -u oneadmin onevnet list
sudo -u oneadmin onevnet show 2
sudo -u oneadmin onevm show 8
```

## 6. Actions complémentaires

- [ ] Identifier et corriger la cause de suppression de `virbr0`.
- [ ] Expliquer l'écart entre l'adresse NIC NAT `.12` dans OpenNebula et le bail DHCP `.120` dans Mint.
- [ ] Réaliser et consigner un test Lab-ISOLATED.
- [ ] Vérifier après redémarrage la restauration des routes persistantes Windows et Mint.
- [ ] Si requis, installer un outil de capture sur Windows et vérifier la réception des trames VLAN 100 sur VMnet1 ; les pings routés ne remplacent pas ce test.
- [ ] Ne pas créer de VM supplémentaire sans vérifier les ressources : dernier relevé disponible, 200/200 CPU et 3 Go/3,8 Go RAM alloués.
