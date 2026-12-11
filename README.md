# NEBULA LAB — Cloud privé et virtualisation avec OpenNebula 7.2

![Bannière NEBULA LAB](assets/banner.svg)

> **Construire. Isoler. Orchestrer.** — Laboratoire pédagogique de cloud privé IaaS.

> **P03 — L2 RSI, Cloud/virtualisation — ESTI**  
> État du laboratoire mis à jour le **10 décembre 2026**.

## Identité du projet

**NEBULA LAB** est le nom de marque du projet P03. Il présente le laboratoire OpenNebula avec une identité visuelle cohérente : bleu nuit, bleu électrique, cyan et indigo. La signature est **« Construire. Isoler. Orchestrer. »**

- [Charte graphique et identité visuelle](docs/branding.md)
- [Présentation de l'équipe projet](docs/equipe.md)
- [Logo vectoriel](assets/logo.svg)

## Présentation

Ce dépôt documente un laboratoire IaaS privé construit avec **OpenNebula 7.2**, FireEdge, KVM/libvirt et trois réseaux virtuels. Il rassemble l'architecture, les procédures, les modèles d'exemple, les scripts de contrôle et les résultats effectivement observés.

La documentation distingue les fonctions **validées**, **configurées** et **non démontrées**. Elle ne prétend pas remplacer les captures d'écran ni les livrables demandés par l'enseignant.

## État final observé du laboratoire

### Infrastructure

| Machine | Rôle | Système | Adresse de gestion | Ressources VMware |
|---|---|---|---|---|
| one-front | Front-end OpenNebula / FireEdge | Ubuntu Server 24.04 | 192.168.137.135 | 2 Go RAM |
| one-node | Hyperviseur KVM/libvirt | Ubuntu Server 24.04 | 192.168.137.136 | 4 Go RAM, 2 vCPU |

OpenNebula : **7.2.0**. Interface FireEdge : http://192.168.137.135:2616. Le réseau de gestion utilise VMware VMnet8 NAT (192.168.137.0/24). Sur one-node, `ens33` est l'interface de gestion ; ne pas la modifier pendant les opérations VLAN. `ens37` est l'interface secondaire de l'expérimentation VLAN.

Les ressources VMware ont été conservées. La capacité du nœud est limitée : le dernier relevé disponible indiquait 200/200 unités CPU et 3 Go de RAM alloués sur environ 3,8 Go. Éviter de créer d'autres VM sans nouvelle mesure.

### Machines virtuelles — état du 10 décembre 2026

| ID | Nom | Système | CPU | RAM | État |
|---:|---|---|---:|---:|---|
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | RUNNING |
| 7 | lubuntu-02 | VM Linux de test | 1 vCPU | 1 Go | UNDEPLOYED |
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop | 1 vCPU | 2 Go | POWEROFF |

**Préservation :** VM5 et VM7 sont conservées. VM7 est UNDEPLOYED pour libérer les ressources ; sa définition, son disque et son snapshot doivent être préservés. Ne pas supprimer ni modifier ces VM sans autorisation explicite.

### Réseaux OpenNebula

| ID | Nom | Pilote | Bridge | Sous-réseau | Résultat |
|---:|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | Passerelle, Internet et DNS testés depuis Mint |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | Configuré ; test final isolé à documenter |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 | 10.100.100.0/24 | Ping Mint ↔ bridge et accès Windows par routage IP validés |

### Validation après arrêt complet du PC — 10 décembre 2026

Après arrêt complet puis redémarrage de l'ordinateur :
- les services systemd `ens37-up.service` (activation de `ens37`) et `onebr-vlan100-address.service` (réapplication de l'adresse du bridge) étaient actifs ;
- la VM8 Linux Mint a été redémarrée et était RUNNING ;
- le NAT fonctionnait : ping de la passerelle `192.168.122.1`, de `8.8.8.8` et de `google.com` réussi (4/4) ;
- le DNS fonctionnait ;
- l'interface VLAN de Mint était active avec `10.100.100.10/24` ;
- le ping Mint vers `10.100.100.1` a réussi (4/4) ;
- l'accès SSH depuis Windows via `one-node` comme bastion a été testé.

Le test valide le chemin **VM Mint ↔ bridge/nœud KVM** sur le VLAN 100. Le 10 décembre, Windows a également joint `one-node` (`192.168.100.10`), la passerelle VLAN (`10.100.100.1`) et Mint (`10.100.100.10`) par routage IP, avec 4/4 réponses à chaque ping. Une capture `tcpdump` a observé des trames `802.1Q`, VLAN 100, sur `ens37`. Les routes Windows/Mint et le transfert IP ont été enregistrés pour persister, mais leur persistance après un nouveau redémarrage n'a pas encore été retestée. Ces résultats ne prouvent pas que VMware transmet les trames taguées jusqu'à l'adaptateur Windows : le trunk 802.1Q jusqu'à Windows reste non démontré.

### Réserves techniques encore ouvertes

1. Une suppression antérieure de `virbr0` par un processus exécuté sous `oneadmin` a été observée dans les journaux. Le NAT fonctionne après redémarrage, mais la cause de cette suppression n'est pas encore identifiée.
2. OpenNebula affiche `192.168.122.12` pour la NIC NAT de VM8, tandis que Mint a reçu le bail DHCP `192.168.122.120`. L'écart doit être expliqué et documenté.
3. Le réseau Lab-ISOLATED est configuré, mais un test de validation final et daté reste à ajouter.
4. Le trunk VLAN externe n'est pas démontré.

## Documentation

- [Architecture du laboratoire](docs/architecture.md)
- [Guide d'installation et de déploiement](docs/installation.md)
- [Réseaux virtuels et VLAN](docs/reseaux.md)
- [Accès Windows et persistance du routage](docs/persistance-reseau.md)
- [Exploitation et dépannage](docs/exploitation.md)
- [Tests, résultats et preuves](docs/tests-validation.md)
- [Rapport de suivi et actions restantes](docs/rapport-actions-utilisateur.md)
- [Guide de démonstration et captures à préparer](docs/guide-demonstration.md)
- [Politique de sécurité](SECURITY.md)

## Arborescence

```text
.
├── README.md
├── assets/
│   ├── banner.svg
│   └── logo.svg
├── LICENSE
├── Fiche_Veille_Technologique_P03_OpenNebula_v2.docx
├── docs/
│   ├── architecture.md
│   ├── installation.md
│   ├── reseaux.md
│   ├── persistance-reseau.md
│   ├── exploitation.md
│   ├── tests-validation.md
│   ├── rapport-actions-utilisateur.md
│   └── guide-demonstration.md
├── scripts/
│   ├── check-front.sh
│   └── check-node.sh
└── templates/
    ├── Lab-VLAN100.net.example
    └── linuxmint-01.tpl.example
```

Les scripts sont des contrôles en lecture seule. Les modèles sont des exemples à adapter : vérifier les IDs, les noms d'interface et les ressources avant toute utilisation.

## Exécuter les contrôles

Sur one-front, depuis une copie locale du dépôt :

```bash
bash scripts/check-front.sh
```

Sur one-node :

```bash
bash scripts/check-node.sh
```

Ces scripts affichent des informations système et OpenNebula ; ils ne modifient pas la configuration.

## Sécurité et données

Ne jamais committer de mots de passe, clés privées, jetons, fichiers d'authentification, fichiers de configuration contenant des secrets, ISO, disques virtuels, sauvegardes ou exports de VM. Les captures destinées à la remise doivent être contrôlées et expurgées de toute donnée sensible avant publication.

## Contribution à la communauté OpenNebula

Une contribution documentaire a été soumise au dépôt officiel OpenNebula : [PR #1223 — Document VLAN checks for virtualized KVM nodes](https://github.com/OpenNebula/one-docs/pull/1223). Elle propose des précisions sur le transport du trafic VLAN 802.1Q lorsque le nœud KVM fonctionne dans une machine virtuelle.

**État au 11 décembre 2026 :** Pull Request ouverte, en attente de revue. Elle constitue une preuve de contribution soumise, et non une contribution déjà acceptée ou fusionnée.

Voir le [détail de la contribution et son suivi](docs/contribution-communautaire.md).

## Livrables restant à fournir par l'équipe

Le dépôt technique est documenté, mais la clôture scolaire complète exige encore des éléments qui doivent provenir du laboratoire et de l'équipe :
- captures d'écran réelles, datées et légendées (FireEdge, inventaire, VM Mint, réseaux, pings, services systemd, SSH et ressources) ;
- test Lab-ISOLATED documenté ;
- clarification de l'écart d'adressage NAT et analyse de l'incident `virbr0` ;
- validation de la persistance des routes après le prochain redémarrage complet ;
- test d'un trunk VLAN 802.1Q jusqu'à Windows si l'enseignant le demande et si VMware/le pilote le permettent ;
- rapport scolaire final conforme au canevas de l'enseignant et vidéo de démonstration.

## Conclusion

Au 10 décembre 2026, le socle OpenNebula 7.2/KVM, la VM Linux Mint, le NAT/Internet/DNS, SSH, le VLAN 100 local et l'accès IP depuis Windows par routage ont été testés. Les trames 802.1Q VLAN 100 ont été observées sur `ens37`. Les routes ont été enregistrées pour persister, mais leur survie au prochain redémarrage reste à vérifier. Le trunk jusqu'à l'adaptateur Windows n'est pas démontré. Les captures réelles et les autres réserves sont listées dans la documentation.
