# Tests, résultats et preuves

**Dernière validation : 10 décembre 2026 — après arrêt complet puis redémarrage du PC.**

## 1. Matrice de validation

| Domaine | Résultat | Statut |
|---|---|---|
| OpenNebula Front-end | Version 7.2.0 | Validé |
| Hôte KVM | one-node enregistré ; hôte ON | Validé |
| Datastores | IDs 0, 1 et 2 présents | Validé |
| VM8 Linux Mint | RUNNING après redémarrage complet | Validé |
| VM5 / VM7 | POWEROFF / UNDEPLOYED ; conservées | État confirmé |
| Lab-NAT | Ping passerelle, IP externe et DNS 4/4 | Validé |
| DNS | google.com résolu et ping 4/4 | Validé |
| Lab-VLAN100 | Mint ↔ bridge, ping 4/4 après redémarrage | Validé localement |
| Windows → one-node / passerelle VLAN / Mint | Trois pings 4/4 par routage IP | Validé |
| Trames 802.1Q VLAN 100 sur ens37 | `tcpdump` affiche ethertype 0x8100, VLAN 100 | Validé côté one-node |
| Routes persistantes Windows et Mint | Enregistrées le 10/12/2026 | Configurées ; redémarrage à vérifier |
| ens37-up.service | active (exited) après redémarrage | Validé |
| onebr-vlan100-address.service | active (running) après redémarrage | Validé |
| SSH Windows → Mint via one-node | Connexion ProxyJump déjà testée | Validé |
| Lab-ISOLATED | VNET configuré ; test final non documenté | À compléter |
| Trunk VLAN jusqu'à Windows | Pas de capture sur VMnet1 ; pings réalisés par routage IP | Non démontré |
| Rapport scolaire et vidéo | Non fournis dans le dépôt | À faire |

## 2. État des VM au 10 décembre 2026

| ID | Nom | État | CPU | RAM |
|---:|---|---|---:|---:|
| 8 | linuxmint-01 | RUNNING | 1 | 1024 Mo |
| 7 | lubuntu-02 | UNDEPLOYED | 1 | 1024 Mo |
| 5 | lubuntu-01 | POWEROFF | 1 | 2 Go |

VM5 et VM7 doivent être préservées. Ne pas les supprimer ou modifier sans autorisation explicite.

## 3. Tests après arrêt complet du PC

### Services persistants sur one-node

Après redémarrage complet :
- `ens37-up.service` était `active (exited)`, avec exécution réussie ;
- `onebr-vlan100-address.service` était `active (running)` ;
- `ens37` était UP.

Le service d'adressage surveille l'existence du bridge `onebr-vlan100` et lui réapplique `10.100.100.1/24` lorsqu'il apparaît.

### NAT et DNS depuis Linux Mint

Commandes exécutées avec succès :

```bash
ping -c 4 192.168.122.1
ping -c 4 8.8.8.8
ping -c 4 google.com
```

Les trois tests ont reçu 4/4 réponses. Le NAT, la connectivité IP externe et la résolution DNS fonctionnaient après le redémarrage complet.

### VLAN 100 depuis Linux Mint

Adresses confirmées :
- VM8 Linux Mint : `10.100.100.10/24` sur l'interface VLAN ;
- bridge/nœud KVM : `10.100.100.1/24` sur `onebr-vlan100`.

Commande et résultat :
```bash
ping -c 4 10.100.100.1
# 4 paquets reçus, 0 % de perte
```

Après le redémarrage, le profil NetworkManager VLAN de Mint a dû être rattaché au nom d'interface actuel `enp4s0` (le nom précédent était `enp9s0`). Le profil est ensuite monté avec succès.

**Portée :** ce test valide le chemin VM Mint ↔ bridge/nœud KVM. Il ne démontre pas le transport du VLAN 100 au-delà du nœud, vers un commutateur physique ou un autre hôte.

## 4. Accès Windows et routage — 10 décembre 2026

VMware VMnet1 est Host-only (`192.168.100.0/24`). Windows utilise `192.168.100.2` et `one-node/ens37` utilise `192.168.100.10/24`. Le transfert IPv4 sur one-node est activé et enregistré dans `/etc/sysctl.d/99-opennebula-routing.conf`.

Les trois tests PowerShell suivants ont réussi avec 4/4 réponses et 0 % de perte :

```powershell
ping 192.168.100.10
ping 10.100.100.1
ping 10.100.100.10
```

La route Windows `10.100.100.0/24 via 192.168.100.10` a été ajoutée avec `route -p` et apparaît dans les itinéraires persistants. La route Mint `192.168.100.0/24 via 10.100.100.1` a été ajoutée au profil NetworkManager `VLAN100`. Ces routes ont été enregistrées, mais elles n'ont pas encore été vérifiées après un redémarrage suivant leur configuration.

Une capture `sudo tcpdump -eni ens37 'vlan 100'` sur one-node a montré `ethertype 802.1Q (0x8100)` et `vlan 100`. Les trames taguées sont donc observées côté `ens37`. Wireshark n'étant pas installé sur Windows, aucune capture de réception n'a été faite sur VMnet1. L'accès Windows–Mint est un accès IP routé ; il ne démontre pas un trunk 802.1Q jusqu'à Windows.

## 5. Réserves techniques

- Les journaux ont montré une suppression antérieure de `virbr0` par un processus exécuté sous `oneadmin`. Le NAT fonctionne après redémarrage, mais la cause de l'incident reste à identifier.
- OpenNebula affiche `192.168.122.12` pour la NIC NAT de VM8 ; Mint a reçu le bail DHCP `192.168.122.120`. Cet écart doit être expliqué avant de figer l'adressage.
- Lab-ISOLATED est configuré, mais son test final n'est pas encore consigné.
- Le trunk VLAN externe reste non démontré.

## 6. Ressources et précautions

Dernier relevé disponible sur one-node : environ 3 Go de RAM alloués sur 3,8 Go et 200/200 unités CPU allouées. Éviter toute nouvelle VM sans nouvelle mesure. Ne pas augmenter les ressources VMware.

## 7. Captures à ajouter par l'équipe

Les captures doivent être réalisées depuis le vrai laboratoire, datées, légendées et vérifiées avant publication. Le dossier local `preuves/` est ignoré par Git par défaut ; ne pas pousser des captures non expurgées.

- [ ] FireEdge et inventaire des VM.
- [ ] `onehost show`, réseaux virtuels et datastores.
- [ ] Bureau Linux Mint et adresses IP après redémarrage.
- [ ] Résultats ping NAT, DNS et VLAN, ainsi que les trois pings depuis Windows.
- [ ] Capture terminal de `tcpdump` montrant `802.1Q` et `vlan 100` sur `ens37`.
- [ ] Table des routes persistantes Windows et profil NetworkManager VLAN100 sur Mint.
- [ ] Interfaces `ens37`, `ens37.100`, `onebr-vlan100`.
- [ ] État des deux services systemd.
- [ ] Session SSH ProxyJump.
- [ ] Ressources CPU/RAM.
- [ ] Test Lab-ISOLATED si exigé.

## 8. Règle de rédaction

- **Validé** : résultat réellement observé et daté.
- **Configuré** : paramètre ou objet présent, sans test complet.
- **À compléter** : preuve ou action manquante.
- **Non démontré** : ne pas conclure au-delà des preuves disponibles.
