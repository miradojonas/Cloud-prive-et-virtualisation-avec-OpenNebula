# Rapport de suivi du P03 et actions à réaliser

**Projet :** P03 — Cloud privé et virtualisation avec OpenNebula 7.2  
**Dépôt :** Cloud-prive-et-virtualisation-avec-OpenNebula  
**Date de rédaction :** 7 décembre 2026  
**Nature :** rapport de suivi et plan d'achèvement, pas rapport final de validation.

## 1. Résumé

Le laboratoire dispose d'un Front-end OpenNebula 7.2, d'un nœud KVM/libvirt, de datastores et de trois réseaux virtuels configurés. Plusieurs VM Linux ont été créées. Des essais antérieurs ont validé certains usages du réseau NAT et le principe de segmentation VLAN dans un laboratoire Linux local.

Deux validations importantes restent à réaliser :
1. terminer et vérifier l'installation graphique de Linux Mint dans la VM ID 8 ;
2. tester une VM connectée à Lab-VLAN100 et documenter le fonctionnement réel du réseau 802.1Q.

## 2. État de l'infrastructure connu

| Élément | État documenté |
|---|---|
| one-front | Ubuntu Server 24.04, 2 Go, 192.168.137.135 |
| one-node | Ubuntu Server 24.04, 4 Go, 2 vCPU, 192.168.137.136 |
| OpenNebula | Version 7.2.0 |
| FireEdge | Port TCP 2616 |
| KVM/libvirt | Installé, nœud intégré |
| Datastores | IDs 0, 1, 2 : system, default, files |
| Lab-NAT | VNET 0, 192.168.122.0/24, virbr0 |
| Lab-ISOLATED | VNET 1, 192.168.123.0/24, virbr1 |
| Lab-VLAN100 | VNET 2, VLAN 100, PHYDEV ens37, READY observé |
| VM 5 lubuntu-01 | POWEROFF lors du dernier relevé, à préserver |
| VM 7 lubuntu-02 | UNDEPLOYED lors du dernier relevé, à préserver |
| VM 8 linuxmint-01 | Démarrage observé, installation Mint à confirmer |

Les états sont ceux du dernier relevé disponible et doivent être recontrôlés avant la remise. Les ressources VMware sont conservées à leur niveau actuel.

## 3. Travail documentaire disponible

- README.md : présentation générale et état synthétique.
- docs/architecture.md : schéma logique et composants.
- docs/installation.md : ordre d'installation et de déploiement.
- docs/reseaux.md : NAT, réseau isolé et procédure VLAN.
- docs/exploitation.md : commandes de contrôle et dépannage.
- docs/tests-validation.md : matrice de tests et preuves.
- docs/rapport-actions-utilisateur.md : présent rapport.
- templates/ : exemples de modèles OpenNebula à adapter.
- scripts/ : contrôles non destructifs de l'environnement.

Les résultats non observés restent marqués comme à valider.

## 4. Ce que l'équipe doit faire elle-même

### Priorité 1 — Terminer Linux Mint

Machine : VM ID 8, linuxmint-01.

1. Ouvrir FireEdge et contrôler l'état de la VM 8.
2. Vérifier dans GRAPHICS l'adresse d'écoute et le port VNC réellement attribués.
3. Accéder à l'installateur Linux Mint et terminer l'installation sur le disque virtuel de 15 Go.
4. Redémarrer et confirmer le démarrage depuis le disque, pas depuis l'ISO.
5. Vérifier le bureau XFCE et le réseau Lab-NAT.
6. Conserver les captures et sorties décrites dans tests-validation.md.

Ne pas retirer l'ISO avant d'avoir confirmé le démarrage autonome du disque.

### Priorité 2 — Valider VLAN 100

Sur one-node, ens37 est réservée aux essais VLAN. ens33 est l'interface de gestion et ne doit pas être modifiée.

1. Lire docs/reseaux.md.
2. Exécuter les contrôles non destructifs des interfaces et du module 802.1Q.
3. Préparer une VM de test indépendante et légère.
4. Attacher cette VM au VNET ID 2 Lab-VLAN100.
5. Déployer et observer les interfaces/bridges effectivement créés.
6. Vérifier l'adressage dans 10.100.100.0/24.
7. Tester la communication avec une seconde VM sur le même segment si les ressources le permettent.
8. Tester l'isolation vers les autres réseaux en tenant compte des routes et pare-feu.
9. Vérifier si les trames 802.1Q sont réellement transportées par la configuration VMware.

Ne pas effectuer ces essais sur VM5 ou VM7 sans accord explicite.

### Priorité 3 — Refaire les tests de base

- Refaire le test SSH entre Front-end et nœud.
- Capturer l'état du nœud, du cluster, des datastores et des VNET.
- Refaire les tests NAT depuis une VM cliente.
- Capturer les ressources disponibles sur le nœud.
- Dater et contextualiser chaque résultat.

### Priorité 4 — Préparer le rendu scolaire

1. Vérifier la consigne officielle P03 et les livrables attendus par l'enseignant.
2. Compléter la fiche de veille technologique existante si nécessaire.
3. Finaliser le rapport technique avec les résultats réels et les captures.
4. Préparer une vidéo de démonstration montrant FireEdge, les VM, les réseaux et les tests.
5. Vérifier que le dépôt ne contient aucun mot de passe, clé privée, ISO, disque virtuel ou secret.

## 5. Ce que ChatGPT peut prendre en charge

- Maintenir et compléter les fichiers Markdown du dépôt.
- Préparer des scripts de contrôle non destructifs.
- Analyser les sorties de commandes et diagnostiquer les erreurs.
- Préparer des modèles OpenNebula adaptés aux valeurs réellement relevées.
- Mettre à jour les statuts et procédures après chaque preuve fournie.
- Rédiger le rapport final et le déroulé de démonstration après validation des tests.

Les résultats graphiques et réseau ne peuvent pas être certifiés sans observation réelle sur les machines.

## 6. Ordre recommandé

| Ordre | Travail | Résultat attendu |
|---:|---|---|
| 1 | Terminer Linux Mint ID 8 | Démarrage depuis le disque, bureau accessible |
| 2 | Tester le NAT de Mint | IP, passerelle et DNS validés |
| 3 | Préparer une VM VLAN de test | VM indépendante sur VNET 2 |
| 4 | Tester VLAN 100 | Interfaces, IP et connectivité observées |
| 5 | Tester l'isolation | Résultats comparatifs interprétés |
| 6 | Collecter les preuves | Captures et sorties datées |
| 7 | Finaliser rapport et vidéo | Livrables prêts |

## 7. Critères de fin du projet

- [ ] Front-end et nœud disponibles.
- [ ] Datastores et trois réseaux visibles.
- [ ] Linux Mint démarre depuis son disque et son bureau est accessible.
- [ ] NAT validé depuis une VM cliente.
- [ ] Une VM testée sur Lab-VLAN100.
- [ ] Fonctionnement et limites de l'isolation VLAN documentés.
- [ ] Preuves datées et cohérentes avec le rapport.
- [ ] Livrables demandés par l'enseignant prêts.

## 8. Conclusion

Le socle OpenNebula est en place et le dépôt dispose d'une documentation organisée. La fin du projet dépend principalement des validations pratiques restant à effectuer sur Linux Mint et le VLAN 100, puis de la collecte des preuves. Ce rapport doit être actualisé après chaque séance.
