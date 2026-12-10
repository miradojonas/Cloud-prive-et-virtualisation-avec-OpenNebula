# Rapport de suivi du P03 — OpenNebula 7.2

**Projet :** P03 — Cloud privé et virtualisation avec OpenNebula  
**Formation :** L2 RSI — Cloud/virtualisation, ESTI  
**Dépôt :** Cloud-prive-et-virtualisation-avec-OpenNebula  
**Mise à jour :** 10 décembre 2026  
**Nature :** rapport de suivi technique et liste des livrables scolaires restants.

## 1. Résumé exécutif

Le laboratoire comporte un Front-end OpenNebula 7.2 avec FireEdge, un hyperviseur KVM/libvirt et trois réseaux virtuels. Linux Mint 22.3 XFCE (VM8) démarre et a été testé après arrêt complet puis redémarrage de l'ordinateur.

Les tests réalisés après ce redémarrage confirment :
- le démarrage de VM8 et l'état RUNNING ;
- le fonctionnement du NAT, l'accès IP externe et la résolution DNS (4/4 réponses aux tests) ;
- le fonctionnement du segment VLAN 100 entre Mint (`10.100.100.10/24`) et le bridge KVM (`10.100.100.1/24`), ping 4/4 ;
- les deux services systemd de persistance VLAN actifs ;
- l'accès SSH à Mint depuis Windows via one-node comme bastion, déjà testé.

Le ping local valide le chemin **VM ↔ bridge/nœud KVM**. Le 10 décembre, Windows a aussi atteint one-node, la passerelle VLAN et Mint par routage IP (4/4 réponses chacun), et `tcpdump` a montré des trames 802.1Q VLAN 100 sur `ens37`. Cela ne démontre pas la réception de trames taguées sur l'adaptateur Windows : le trunk jusqu'à Windows reste non démontré.

## 2. État des machines virtuelles au 10 décembre

| ID | Nom | État | CPU | RAM | Consigne |
|---:|---|---|---:|---:|---|
| 8 | linuxmint-01 | RUNNING | 1 | 1 Go | VM de validation/démonstration |
| 7 | lubuntu-02 | UNDEPLOYED | 1 | 1 Go | Préserver définition, disque et snapshot |
| 5 | lubuntu-01 | POWEROFF | 1 | 2 Go | Préserver |

Aucune de ces VM ne doit être supprimée. VM5 et VM7 ne doivent pas être modifiées sans autorisation explicite.

## 3. État des composants

| Élément | État |
|---|---|
| one-front | Ubuntu Server 24.04, 2 Go, 192.168.137.135 |
| one-node | Ubuntu Server 24.04, 4 Go, 2 vCPU, 192.168.137.136 |
| OpenNebula | 7.2.0 |
| FireEdge | TCP 2616 |
| KVM/libvirt | Hôte enregistré et monitoré |
| Datastores | IDs 0, 1 et 2 |
| Lab-NAT | Passerelle, Internet et DNS testés après redémarrage |
| Lab-ISOLATED | VNET configuré ; test final à consigner |
| Lab-VLAN100 | Ping VM8 ↔ bridge KVM réussi après redémarrage ; accès IP depuis Windows par routage validé |
| ens37-up.service | active (exited) après redémarrage |
| onebr-vlan100-address.service | active (running) après redémarrage |

## 4. Ressources et contraintes

Dernier relevé disponible d'OpenNebula sur one-node : environ 3 Go de RAM alloués sur 3,8 Go et 200/200 unités CPU allouées. Le laboratoire est donc proche de sa capacité CPU déclarée.

Conserver les ressources VMware actuelles. Ne pas augmenter la RAM et ne pas démarrer d'autres VM sans nouvelle mesure. Ne pas toucher à VM5 ni VM7 sans accord.

## 5. Travail réalisé

- Installation du Front-end OpenNebula 7.2 et FireEdge.
- Installation et rattachement du nœud KVM/libvirt.
- Mise en place des datastores system/default/files.
- Création des VNET Lab-NAT, Lab-ISOLATED et Lab-VLAN100.
- Installation de Linux Mint 22.3 XFCE dans VM8.
- Configuration de deux interfaces réseau pour Mint : NAT et VLAN100.
- Configuration des services systemd pour activer `ens37`, lui attribuer `192.168.100.10/24` et réappliquer l'adresse du bridge VLAN.
- Activation persistante du transfert IPv4 sur one-node (`net.ipv4.ip_forward=1`).
- Enregistrement de la route Windows vers `10.100.100.0/24` avec `route -p`.
- Enregistrement de la route retour Windows dans le profil NetworkManager `VLAN100` de Mint.
- Tests Windows vers `192.168.100.10`, `10.100.100.1` et `10.100.100.10` : 4/4 réponses à chaque ping.
- Capture `tcpdump` confirmant les trames `802.1Q`, VLAN 100, sur `ens37`.
- Après arrêt complet du PC : vérification de l'état actif des deux services, de ens37 UP et du démarrage de VM8.
- Après redémarrage : tests ping vers la passerelle NAT, une IP externe, un nom DNS et le bridge VLAN, tous avec 4/4 réponses.
- Accès SSH depuis Windows via one-node comme bastion testé.

## 6. Réserves techniques

### 6.1. Incident antérieur sur virbr0

Les journaux ont montré qu'un processus exécuté sous oneadmin avait supprimé `virbr0` lors d'un incident antérieur. Le réseau libvirt default est désormais actif, persistant et en autostart ; le NAT fonctionne après le redémarrage complet. La cause de la suppression n'a toutefois pas encore été identifiée et corrigée.

### 6.2. Écart d'adressage NAT de VM8

OpenNebula affiche `192.168.122.12` pour la NIC NAT, tandis que le système Mint a reçu le bail DHCP `192.168.122.120`. La connectivité NAT fonctionne, mais il faut examiner la configuration réseau et le bail DHCP avant de déclarer l'adressage parfaitement cohérent.

### 6.3. Portée du VLAN et accès Windows

Les pings depuis Windows vers la passerelle VLAN et Mint fonctionnent par routage IP à travers `one-node`. `tcpdump` a observé des trames taguées VLAN 100 sur `ens37`. En revanche, aucune capture sur l'adaptateur VMnet1 de Windows n'a été réalisée (Wireshark absent). Il est donc exact de conclure que le VLAN 100 est opérationnel sur le nœud et accessible depuis Windows par routage ; il n'est pas exact d'affirmer que le trunk 802.1Q est transmis jusqu'à Windows.

Les routes Windows et Mint, ainsi que le transfert IP, ont été enregistrés comme persistants le 10 décembre 2026. La restauration effective de ces routes après un prochain redémarrage reste à vérifier.

## 7. Actions restantes

### Techniques
- [ ] Identifier la cause de suppression de `virbr0` et appliquer un correctif durable.
- [ ] Clarifier l'écart entre `192.168.122.12` dans OpenNebula et `192.168.122.120` dans Mint.
- [ ] Réaliser et documenter un test du réseau Lab-ISOLATED.
- [ ] Vérifier après redémarrage la restauration des routes persistantes Windows et Mint.
- [ ] Tester la réception de trames VLAN 100 sur VMnet1 côté Windows si le trunk externe est exigé et si VMware/le pilote le permettent ; sinon conserver explicitement cette limite dans le rapport.

### Preuves et livrables scolaires
- [ ] Captures FireEdge, inventaire VM, hôte KVM et datastores.
- [ ] Captures des interfaces et adresses Mint après redémarrage.
- [ ] Captures des tests NAT, DNS et VLAN, ainsi que des pings Windows vers one-node, la passerelle VLAN et Mint.
- [ ] Capture `tcpdump` des trames 802.1Q VLAN 100 sur `ens37`.
- [ ] Capture des routes persistantes Windows et Mint.
- [ ] Captures des deux services systemd.
- [ ] Capture de la session SSH ProxyJump.
- [ ] Capture des ressources CPU/RAM.
- [ ] Rapport scolaire final conforme au canevas de l'enseignant.
- [ ] Vidéo de démonstration courte.
- [ ] Vérification du barème et de la liste exacte des livrables de l'ESTI.

## 8. Actions manuelles de l'équipe

Les fichiers de documentation et les scripts de contrôle peuvent être préparés dans le dépôt. En revanche, l'équipe doit encore réaliser et fournir les captures réelles, le test Lab-ISOLATED, les éventuels essais de trunk externe, la vidéo et la validation de conformité aux consignes de l'enseignant.

## 9. Conclusion

Au 10 décembre 2026, le socle OpenNebula 7.2/KVM, la VM Linux Mint, le NAT/Internet/DNS, SSH et la communication VLAN locale entre la VM et le nœud KVM ont été testés après arrêt complet du PC. Les états des VM et des services persistants ont également été confirmés. Le dépôt décrit ces résultats sans surestimer la portée du VLAN. La clôture scolaire complète reste conditionnée aux preuves visuelles, au test Lab-ISOLATED, aux clarifications techniques et aux livrables demandés par l'enseignant.
