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
| Lab-VLAN100 | Mint 10.100.100.10 ↔ bridge 10.100.100.1, ping 4/4 | Validé localement |
| ens37-up.service | active (exited) après redémarrage | Validé |
| onebr-vlan100-address.service | active (running) après redémarrage | Validé |
| SSH Windows → Mint via one-node | Connexion ProxyJump déjà testée | Validé |
| Lab-ISOLATED | VNET configuré ; test final non documenté | À compléter |
| Trunk VLAN externe | Aucun test externe concluant | Non démontré |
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

## 4. Réserves techniques

- Les journaux ont montré une suppression antérieure de `virbr0` par un processus exécuté sous `oneadmin`. Le NAT fonctionne après redémarrage, mais la cause de l'incident reste à identifier.
- OpenNebula affiche `192.168.122.12` pour la NIC NAT de VM8 ; Mint a reçu le bail DHCP `192.168.122.120`. Cet écart doit être expliqué avant de figer l'adressage.
- Lab-ISOLATED est configuré, mais son test final n'est pas encore consigné.
- Le trunk VLAN externe reste non démontré.

## 5. Ressources et précautions

Dernier relevé disponible sur one-node : environ 3 Go de RAM alloués sur 3,8 Go et 200/200 unités CPU allouées. Éviter toute nouvelle VM sans nouvelle mesure. Ne pas augmenter les ressources VMware.

## 6. Captures à ajouter par l'équipe

Les captures doivent être réalisées depuis le vrai laboratoire, datées, légendées et vérifiées avant publication. Le dossier local `preuves/` est ignoré par Git par défaut ; ne pas pousser des captures non expurgées.

- [ ] FireEdge et inventaire des VM.
- [ ] `onehost show`, réseaux virtuels et datastores.
- [ ] Bureau Linux Mint et adresses IP après redémarrage.
- [ ] Résultats ping NAT, DNS et VLAN.
- [ ] Interfaces `ens37`, `ens37.100`, `onebr-vlan100`.
- [ ] État des deux services systemd.
- [ ] Session SSH ProxyJump.
- [ ] Ressources CPU/RAM.
- [ ] Test Lab-ISOLATED si exigé.

## 7. Règle de rédaction

- **Validé** : résultat réellement observé et daté.
- **Configuré** : paramètre ou objet présent, sans test complet.
- **À compléter** : preuve ou action manquante.
- **Non démontré** : ne pas conclure au-delà des preuves disponibles.
