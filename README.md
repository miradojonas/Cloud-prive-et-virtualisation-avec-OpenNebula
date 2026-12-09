# Projet Cloud privé et virtualisation avec OpenNebula 7.2

## 1. Présentation

Projet P03 (L2 RSI – Cloud/virtualisation, ESTI) : mise en place d'un laboratoire de cloud privé IaaS avec **OpenNebula 7.2**, FireEdge, KVM/libvirt et des réseaux virtuels.

Cette documentation décrit l'état constaté au **9 décembre 2026**. Les fonctions non testées de bout en bout restent explicitement identifiées.

## 2. Architecture

| Machine | Rôle | Système | Adresse de gestion | Ressources VMware |
|---|---|---|---|---|
| one-front | Front-end OpenNebula / FireEdge | Ubuntu Server 24.04 | 192.168.137.135 | 2 Go RAM |
| one-node | Hyperviseur KVM/libvirt | Ubuntu Server 24.04 | 192.168.137.136 | 4 Go RAM, 2 vCPU |

Le PC hôte utilise un Intel Core i5-3230M. Les ressources VMware sont conservées à leur niveau actuel. Ne pas augmenter la RAM ni modifier ens33 pendant les essais VLAN.

- Gestion : VMware VMnet8 NAT, sous-réseau 192.168.137.0/24.
- Interface secondaire VLAN sur one-node : ens37, VMware VMnet1 Host-only.
- FireEdge : http://192.168.137.135:2616.

Détails : [architecture](docs/architecture.md).

## 3. Réseaux OpenNebula

| ID | Nom | Pilote | Bridge | Sous-réseau | Validation |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | Passerelle, Internet et DNS testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | Réseau configuré ; tests finaux à refaire |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | Ping VM8 ↔ bridge/nœud réussi |

### VLAN 100 — état réel

Le 9 décembre 2026, la VM8 Linux Mint a été reliée au VNET Lab-VLAN100 avec l'adresse 10.100.100.10/24. Sur one-node, ens37.100 et onebr-vlan100 ont été créés et observés UP ; les ports du bridge étaient en forwarding.

L'adresse 10.100.100.1/24 a été attribuée au bridge. Le ping depuis Mint vers 10.100.100.1 a réussi (4/4 paquets). Le ping depuis one-node vers 10.100.100.10 avait également réussi (4/4).

Deux services systemd ont été configurés et activés sur one-node :
- ens37-up.service : active ens37 au démarrage ;
- onebr-vlan100-address.service : surveille l'apparition du bridge et réapplique 10.100.100.1/24.

La validation confirme le chemin **VM ↔ bridge/nœud KVM**. Elle ne démontre pas le transport du VLAN 100 à travers VMware vers un commutateur physique ou un autre hôte. Ce point reste non validé.

Détails : [réseaux et VLAN](docs/reseaux.md).

## 4. Machines virtuelles

| ID | Nom | Système | CPU | RAM | Dernier état connu |
|---:|---|---|---:|---:|---|
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop | 1 vCPU | 2 Go | POWEROFF |
| 7 | lubuntu-02 | VM de test Linux | 1 vCPU | 1 Go | UNDEPLOYED |
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | RUNNING |

La VM8 possède une NIC Lab-NAT et une NIC Lab-VLAN100. Linux Mint accède à Internet et l'accès SSH depuis Windows via one-node comme bastion a été testé.

**Préservation :** ne pas supprimer ni modifier VM5. VM7 est UNDEPLOYED pour libérer les ressources ; sa définition, son disque et son snapshot doivent être conservés.

## 5. Capacité et précautions

Dernier relevé OpenNebula : environ 3 Go de RAM alloués sur 3,8 Go et 200/200 unités CPU allouées. Éviter toute nouvelle VM. Ne pas augmenter les ressources VMware.

Le NAT fonctionne après le redémarrage contrôlé : le réseau libvirt default est actif, persistant et en autostart, et virbr0 possède 192.168.122.1/24. Toutefois, une suppression de virbr0 par un processus oneadmin a été observée dans les journaux avant le redémarrage. La cause doit encore être identifiée et corrigée.

Un écart d'adressage reste à clarifier : OpenNebula affiche 192.168.122.12 pour la NIC NAT de VM8, tandis qu'un bail DHCP 192.168.122.120 a été observé dans Mint.

## 6. Contenu du dépôt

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

Les scripts sont des contrôles en lecture seule. Les modèles sont des exemples : vérifier les IDs et les paramètres avant utilisation.

## 7. État d'avancement

### Validé
- Front-end OpenNebula 7.2 et hôte KVM enregistrés.
- Trois VNET configurés.
- VM Linux Mint 22.3 XFCE installée et démarrée.
- Connectivité NAT et résolution DNS testées.
- Communication VM8 ↔ bridge/nœud sur VLAN 100 testée.
- Activation automatique de ens37 configurée avec systemd.
- Attribution automatique de l'adresse du bridge VLAN configurée avec systemd.
- SSH vers Mint depuis Windows via ProxyJump testé.

### À terminer
- Identifier et corriger la suppression antérieure de virbr0.
- Vérifier l'écart entre l'adresse NAT .12 déclarée par OpenNebula et le bail .120 observé dans Mint.
- Si l'objectif scolaire exige un trunk externe, tester le transport VLAN au-delà du nœud KVM ; sinon documenter cette limite.
- Rassembler les captures d'écran réelles, finaliser le rapport scolaire et réaliser la vidéo demandée.

## 8. Sécurité

Ne jamais publier de mots de passe, clés privées, fichiers d'authentification, secrets, ISO, disques virtuels ou sauvegardes de VM. Le fichier .gitignore exclut les principaux formats sensibles et volumineux.

## 9. Conclusion

Le socle OpenNebula, le réseau NAT, Linux Mint et le segment VLAN local VM↔nœud sont opérationnels selon les tests réalisés. Le trunk VLAN externe n'est pas démontré. La clôture complète du P03 dépend encore de la stabilisation définitive de virbr0, de la clarification de l'adressage NAT et des livrables scolaires.
