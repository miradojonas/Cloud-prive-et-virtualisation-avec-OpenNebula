# Projet Cloud privé et virtualisation avec OpenNebula 7.2

## 1. Présentation

Ce projet P03 met en place un laboratoire de cloud privé avec **OpenNebula 7.2**, KVM/libvirt et plusieurs réseaux virtuels. L'objectif est de gérer des machines virtuelles depuis FireEdge, d'organiser leur stockage et de tester la segmentation réseau.

Le laboratoire comprend deux machines virtuelles VMware :
- **one-front** : Front-end OpenNebula et FireEdge.
- **one-node** : hyperviseur KVM/libvirt qui héberge les VM clientes.

> **État du projet :** le socle OpenNebula est installé. L'installation de Linux Mint dans la VM ID 8 et la validation de bout en bout du VLAN 100 restent à terminer. Les statuts ci-dessous correspondent aux dernières observations disponibles et doivent être revérifiés avant le rendu.

## 2. Architecture du laboratoire

| Machine | Rôle | Système | Adresse de gestion | Ressources |
|---|---|---|---|---|
| one-front | Front-end OpenNebula | Ubuntu Server 24.04 | 192.168.137.135 | 2 Go RAM |
| one-node | Hyperviseur KVM | Ubuntu Server 24.04 | 192.168.137.136 | 4 Go RAM, 2 vCPU |

PC physique : Intel Core i5-3230M, 2 cœurs physiques / 4 processeurs logiques, environ 10 Go de RAM.

### Réseaux VMware

| Réseau | Type | Sous-réseau | Utilisation |
|---|---|---|---|
| VMnet8 | NAT | 192.168.137.0/24 | Gestion et communication des serveurs |
| VMnet1 | Host-only | 192.168.100.0/24 | Interface secondaire pour essais VLAN |

Sur one-node :
- `ens33` : interface de gestion sur VMnet8, adresse `192.168.137.136/24`. **Ne pas la modifier pendant les tests VLAN.**
- `ens37` : seconde interface sur VMnet1, réservée aux expérimentations 802.1Q.

Les ressources VMware sont volontairement conservées à leur niveau actuel compte tenu des limites du PC physique.

Schéma détaillé : [docs/architecture.md](docs/architecture.md).

## 3. Composants installés

### Front-end (one-front)
- OpenNebula 7.2.0.
- FireEdge.
- OpenSSH Server.

Interface Web : http://192.168.137.135:2616  
Service OpenNebula : TCP 2633.

### Nœud (one-node)
- KVM / QEMU.
- libvirt.
- opennebula-node-kvm.
- Outils réseau et de gestion des disques.

La communication SSH entre l'utilisateur de service `oneadmin` du Front-end et le nœud a été configurée et testée.

## 4. Cluster et stockage

Le cluster OpenNebula utilisé est `default`.

| ID datastore | Nom | Type |
|---|---|---|
| 0 | system | SYSTEM |
| 1 | default | IMAGE |
| 2 | files | FILES |

Commandes de consultation :

```bash
sudo -u oneadmin onehost list
sudo -u oneadmin onecluster show 0
sudo -u oneadmin onedatastore list
```

## 5. Réseaux virtuels OpenNebula

| ID | Nom | Pilote | Bridge | Sous-réseau | État de validation |
|---|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 | Tests NAT précédents réussis ; à refaire pour preuve |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 | Configuré ; tests finaux à documenter |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 prévu | 10.100.100.0/24 | VNET créé/READY ; trafic réel à valider |

### Lab-NAT
- Passerelle : `192.168.122.1`.
- DNS déclaré : `8.8.8.8`.
- Pool : `192.168.122.10–192.168.122.49`.

Les essais antérieurs avec Alpine ont vérifié DHCP, ping de la passerelle, accès IP externe et résolution DNS.

### Lab-ISOLATED
- Passerelle déclarée : `192.168.123.1`.
- Pool : `192.168.123.10–192.168.123.50`.

La VM lubuntu-02 a précédemment utilisé `192.168.123.10` sur ce réseau.

### Lab-VLAN100
Paramètres OpenNebula connus :
- `VN_MAD="802.1Q"`
- `PHYDEV="ens37"`
- `VLAN_ID="100"`
- `BRIDGE="onebr-vlan100"`
- Pool : `10.100.100.10–10.100.100.50`

Le réseau est enregistré dans OpenNebula et a été vu à l'état `READY`. Le pilote 802.1Q est présent sur le nœud. Une création locale de sous-interface VLAN a été testée manuellement, mais **cela ne démontre pas encore le transport VLAN de bout en bout dans VMware**. Il faut attacher une VM de test au VNET 2, vérifier les interfaces/bridges réellement créés, puis tester l'adressage et le trafic.

Détails : [docs/reseaux.md](docs/reseaux.md).

## 6. Machines virtuelles clientes

| ID | Nom | OS / usage | CPU | RAM | Dernier état connu |
|---|---|---|---:|---:|---|
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop (Cinnamon) | 1 vCPU | 2 Go | POWEROFF |
| 7 | lubuntu-02 | VM de test Linux | 1 vCPU | 1 Go | UNDEPLOYED |
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | Démarrage observé ; installation à confirmer |

La VM 7 a été mise en état `UNDEPLOYED` pour libérer les ressources de l'hyperviseur. Sa définition et ses données doivent être conservées. La VM 5 doit également être préservée.

La VM Linux Mint ID 8 a été instanciée avec un disque système de 15 Go et une ISO d'installation. Il reste à confirmer que l'installation sur disque est terminée et que le système démarre sans l'ISO.

## 7. Tests réalisés et limites

### Résultats antérieurs
- Réseau NAT : tests DHCP, passerelle, connectivité IP externe et DNS réussis depuis une VM Alpine.
- VLAN en laboratoire Linux local : tests de communication dans un même VLAN et de séparation entre VLAN différents effectués avec des bridges/espaces de noms réseau.

### Ce qui n'est pas encore démontré
- Linux Mint installé et utilisable de manière autonome sur son disque.
- Connectivité finale de Linux Mint sur Lab-NAT.
- Déploiement d'une VM OpenNebula sur Lab-VLAN100.
- Transport 802.1Q à travers la configuration VMware.
- Tests de connectivité et d'isolation réels entre VM OpenNebula sur les réseaux concernés.

Ne pas présenter un VNET en état READY ou un test de bridge local comme preuve d'un VLAN opérationnel de bout en bout.

## 8. Documentation et outils du dépôt

- [Architecture du laboratoire](docs/architecture.md)
- [Guide d'installation et de déploiement](docs/installation.md)
- [Réseaux virtuels et validation VLAN](docs/reseaux.md)
- [Exploitation et dépannage](docs/exploitation.md)
- [Plan de tests et preuves](docs/tests-validation.md)
- [Rapport des actions à réaliser par l'équipe](docs/rapport-actions-utilisateur.md)
- [Exemple de VNET VLAN 100](templates/Lab-VLAN100.net.example)
- [Exemple de modèle Linux Mint](templates/linuxmint-01.tpl.example)
- [Contrôles Front-end](scripts/check-front.sh)
- [Contrôles nœud KVM](scripts/check-node.sh)

Les scripts fournis sont des contrôles non destructifs. Les modèles sont des exemples à adapter : leurs IDs ne doivent pas être utilisés sans vérification.

## 9. Prochaines étapes

- [ ] Terminer l'installation de Linux Mint ID 8 et confirmer le démarrage sur disque.
- [ ] Vérifier le bureau XFCE, l'adresse IP, la passerelle et le DNS de Mint.
- [ ] Préparer une VM de test indépendante sur Lab-VLAN100.
- [ ] Vérifier les interfaces VLAN/bridges créés au déploiement.
- [ ] Tester l'adressage, la connectivité et l'isolation VLAN.
- [ ] Refaire et capturer les tests NAT, SSH, services et ressources.
- [ ] Rassembler les preuves datées.
- [ ] Finaliser le rapport scolaire et la vidéo de démonstration selon la consigne de l'enseignant.

## 10. Conclusion

Le socle du cloud privé OpenNebula 7.2 est installé : Front-end, nœud KVM, cluster, datastores et trois réseaux virtuels configurés. Des essais antérieurs ont validé le NAT et le principe de segmentation VLAN dans un environnement Linux local.

Le projet reste en cours jusqu'à la validation de Linux Mint et du VLAN 100 de bout en bout. Les résultats finaux devront être accompagnés de captures et de commandes exécutées au moment de la recette.
