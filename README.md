# Projet Cloud privé et virtualisation avec OpenNebula 7.2

## 1. Présentation

Projet P03 (L2 RSI – Cloud/virtualisation, ESTI) : mise en place d'un laboratoire de cloud privé IaaS avec **OpenNebula 7.2**, FireEdge, KVM/libvirt et des réseaux virtuels.

Le dépôt documente l'installation, l'architecture, les réseaux, l'exploitation, les tests et les limites constatées. Il décrit l'état réel du laboratoire au 9 décembre 2026 ; les tests non réalisés ne sont pas présentés comme validés.

## 2. Architecture

| Machine | Rôle | OS | Adresse de gestion | Ressources VMware |
|---|---|---|---|---|
| one-front | Front-end OpenNebula / FireEdge | Ubuntu Server 24.04 | 192.168.137.135 | 2 Go RAM |
| one-node | Hyperviseur KVM/libvirt | Ubuntu Server 24.04 | 192.168.137.136 | 4 Go RAM, 2 vCPU |

Hôte physique : Intel Core i5-3230M, 2 cœurs physiques / 4 processeurs logiques. Les ressources VMware sont volontairement maintenues à leur niveau actuel.

- `ens33` sur one-node : gestion via VMware NAT, `192.168.137.136/24`. Ne pas modifier pendant les essais VLAN.
- `ens37` : seconde interface VMware Host-only, utilisée pour l'expérimentation 802.1Q.
- FireEdge : `http://192.168.137.135:2616`.

## 3. Composants

- OpenNebula 7.2.0 et FireEdge sur one-front.
- KVM/QEMU, libvirt et pilote OpenNebula KVM sur one-node.
- Datastores OpenNebula : ID 0 `system`, ID 1 `default`, ID 2 `files`.
- Accès SSH au nœud et accès SSH à la VM Linux Mint testés.

## 4. Réseaux OpenNebula

| ID | Nom | Pilote | Bridge | Sous-réseau | État constaté |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | NAT et accès Internet testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | VNET READY ; ancienne VM de test sur ce réseau |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | VM8 reliée au bridge ; ping VM↔nœud réussi |

### Lab-NAT

Passerelle `192.168.122.1`, DNS déclaré `8.8.8.8`, pool OpenNebula `192.168.122.10–192.168.122.49`. Depuis Linux Mint, les tests vers la passerelle, `8.8.8.8` et un nom DNS ont réussi. Le réseau libvirt `default` est marqué pour démarrage automatique.

**Point de vigilance :** le bridge `virbr0` a déjà été supprimé/recréé pendant le dépannage. L'adresse de passerelle a été restaurée et le NAT fonctionne actuellement, mais la cause de cette suppression et la persistance après redémarrage restent à sécuriser.

### Lab-ISOLATED

Réseau `192.168.123.0/24`, bridge `virbr1`, passerelle déclarée `192.168.123.1`. La VM7 a précédemment utilisé `192.168.123.10`.

### Lab-VLAN100

Paramètres : `VN_MAD=802.1Q`, `PHYDEV=ens37`, `VLAN_ID=100`, bridge `onebr-vlan100`, réseau `10.100.100.0/24`, pool `.10–.50`.

Validation observée le 9 décembre 2026 :
- VNET 2 en état READY.
- Interface `ens37.100` UP.
- Bridge `onebr-vlan100` UP.
- Interfaces `ens37.100` et `one-8-1` en état forwarding sur le bridge.
- VM8 Linux Mint configurée en `10.100.100.10/24`.
- Ping entre one-node et la VM Mint, puis entre Mint et l'adresse de test `10.100.100.1` du bridge, réussi.

**Limite :** l'adresse `10.100.100.1` a été ajoutée manuellement au bridge pour le test. Le transport des tags 802.1Q au-delà du nœud, notamment à travers VMware vers un équipement ou un autre hôte, n'a pas été démontré. Ne pas présenter ce test comme une validation d'un trunk physique.

Détails : [docs/reseaux.md](docs/reseaux.md).

## 5. Machines virtuelles

| ID | Nom | Système / usage | CPU | RAM | État au dernier relevé |
|---:|---|---|---:|---:|---|
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop | 1 vCPU | 2 Go | POWEROFF |
| 7 | lubuntu-02 | VM de test Linux | 1 vCPU | 1 Go | UNDEPLOYED |
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | RUNNING |

VM7 a été mise en état UNDEPLOYED pour libérer des ressources ; sa définition, son disque et son snapshot doivent être préservés. VM5 doit également être préservée. Ne pas supprimer ni modifier ces VM sans autorisation.

Linux Mint ID 8 possède deux interfaces OpenNebula : Lab-NAT et Lab-VLAN100. L'accès SSH depuis Windows via le nœud comme bastion a été testé avec succès.

## 6. Capacité et précautions

Dernier relevé OpenNebula du 9 décembre 2026 :
- mémoire allouée : 3 Go sur 3,8 Go ;
- CPU alloué : 200/200 ;
- datastore système : environ 17,8 Go libres.

La capacité CPU est entièrement réservée selon OpenNebula. Ne pas créer de VM supplémentaire ni augmenter les ressources VMware avant une nouvelle mesure et une décision explicite.

## 7. Contenu du dépôt

- [Architecture](docs/architecture.md)
- [Installation](docs/installation.md)
- [Réseaux et VLAN](docs/reseaux.md)
- [Exploitation et dépannage](docs/exploitation.md)
- [Tests et preuves](docs/tests-validation.md)
- [Rapport de suivi et actions restantes](docs/rapport-actions-utilisateur.md)
- [Exemple de VNET VLAN100](templates/Lab-VLAN100.net.example)
- [Exemple de modèle Linux Mint](templates/linuxmint-01.tpl.example)
- [Contrôles du Front-end](scripts/check-front.sh)
- [Contrôles du nœud KVM](scripts/check-node.sh)

Les scripts sont des contrôles en lecture seule. Les modèles sont des exemples : adapter et vérifier les IDs avant toute utilisation.

## 8. État d'avancement

### Validé
- Front-end OpenNebula 7.2 et nœud KVM enregistrés.
- Trois VNET présents et en état READY au dernier relevé.
- Linux Mint démarre et accède à Internet.
- Communication VM8 ↔ bridge VLAN100 ↔ nœud testée.
- Accès SSH à Linux Mint depuis Windows via `ssh -J` testé.
- VM5 et VM7 toujours présentes.

### À finaliser
- Corriger durablement la cause de suppression/recréation de `virbr0` et vérifier la persistance du NAT après redémarrage.
- Vérifier l'écart entre l'adresse NAT déclarée par OpenNebula pour VM8 (`192.168.122.12`) et l'adresse DHCP observée dans Mint (`192.168.122.120`).
- Démontrer ou documenter explicitement la limite du transport VLAN à travers VMware ; le test VM↔nœud seul ne prouve pas un trunk physique.
- Refaire les captures datées, finaliser le rapport scolaire et préparer la vidéo demandée par l'enseignant.

## 9. Sécurité et fichiers à ne pas publier

Ne jamais versionner les mots de passe, clés privées, fichiers d'authentification, secrets, ISO, disques virtuels, sauvegardes de VM ou configurations contenant des identifiants. Le fichier `.gitignore` couvre les extensions et dossiers courants.

## 10. Conclusion

Le socle du cloud privé est opérationnel et les principaux réseaux sont configurés. Linux Mint, l'accès Internet, l'accès SSH et le segment VLAN entre la VM et le nœud ont été testés. La persistance du NAT et la portée réelle du VLAN dans l'environnement VMware restent des points à terminer avant de déclarer le P03 complètement validé.
