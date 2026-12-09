# Rapport de suivi du P03 — OpenNebula 7.2

**Projet :** P03 — Cloud privé et virtualisation avec OpenNebula  
**Formation :** L2 RSI — Cloud/virtualisation, ESTI  
**Dépôt :** Cloud-prive-et-virtualisation-avec-OpenNebula  
**Mise à jour :** 9 décembre 2026  
**Nature :** état d'avancement et plan de clôture ; ce document n'est pas encore le rapport scolaire final.

## 1. Résumé exécutif

Le socle du laboratoire est en place : Front-end OpenNebula 7.2, FireEdge, nœud KVM/libvirt, datastores et trois réseaux virtuels. La VM Linux Mint ID 8 démarre, accède à Internet et est joignable en SSH depuis Windows via one-node.

Le VLAN 100 est désormais validé **entre la VM Mint et le bridge/nœud KVM** : le ping de Mint vers 10.100.100.1 a réussi avec 4 paquets reçus. Deux services systemd ont été activés pour mettre ens37 UP au démarrage et réappliquer l'adresse IPv4 du bridge lorsqu'il existe.

Deux limites importantes restent à traiter :
1. virbr0 a été supprimé puis recréé lors d'un dépannage. Le NAT fonctionne à nouveau, mais la cause de cette suppression doit être identifiée et corrigée.
2. Le test VLAN local ne démontre pas le transport des tags 802.1Q au-delà du nœud, à travers VMware vers un trunk externe.

## 2. État des composants

| Élément | État au dernier relevé |
|---|---|
| one-front | Ubuntu Server 24.04, 2 Go, 192.168.137.135 |
| one-node | Ubuntu Server 24.04, 4 Go, 2 vCPU, 192.168.137.136 |
| OpenNebula | 7.2.0 |
| FireEdge | TCP 2616 |
| KVM/libvirt | Hôte enregistré et monitoré |
| Datastores | IDs 0, 1, 2 |
| Lab-NAT | Connectivité passerelle, Internet et DNS testée |
| Lab-ISOLATED | VNET configuré ; tests finaux à refaire |
| Lab-VLAN100 | VM8 ↔ bridge/nœud testé, ping 4/4 |
| ens37-up.service | Activé pour mettre ens37 UP au démarrage |
| onebr-vlan100-address.service | Activé pour réappliquer 10.100.100.1/24 au bridge |
| VM5 lubuntu-01 | POWEROFF ; à préserver |
| VM7 lubuntu-02 | UNDEPLOYED ; à préserver |
| VM8 linuxmint-01 | RUNNING ; accès Internet, VLAN local et SSH testés |

## 3. Ressources

Dernier relevé OpenNebula :
- mémoire totale : environ 3,8 Go ; mémoire allouée : 3 Go ;
- CPU total : 200 ; CPU alloué : 200/200 ;
- datastore système : environ 17,8 Go libres au dernier relevé.

Conserver les ressources VMware actuelles. Ne pas créer d'autre VM sans nouvelle mesure et ne pas modifier VM5 ou VM7 sans accord explicite. Préserver la définition, le disque et le snapshot de VM7.

## 4. Travail réalisé

- Installation du Front-end OpenNebula 7.2 et FireEdge.
- Installation et rattachement du nœud KVM.
- Mise en place des datastores system/default/files.
- Création des VNET Lab-NAT, Lab-ISOLATED et Lab-VLAN100.
- Installation et démarrage de Linux Mint 22.3 XFCE dans VM8.
- Restauration de la passerelle NAT et tests ping passerelle, IP externe et DNS réussis.
- Activation de l'autostart du réseau libvirt default ; après redémarrage contrôlé, le réseau était actif et virbr0 avait 192.168.122.1/24.
- Configuration de la NIC VLAN de Mint à 10.100.100.10/24.
- Vérification du bridge VLAN et des ports en forwarding.
- Ping entre Mint et le bridge/nœud sur VLAN100 : 4/4 reçus.
- Activation de ens37-up.service et onebr-vlan100-address.service.
- Connexion SSH depuis Windows vers Mint via one-node comme bastion.

## 5. Actions techniques restantes

### Priorité 1 — Stabiliser le NAT

1. Examiner les journaux et la configuration OpenNebula pour identifier quel composant a supprimé virbr0.
2. Corriger la source de suppression sans interrompre les VM ni modifier ens33.
3. Effectuer un redémarrage contrôlé et vérifier virbr0, 192.168.122.1/24 et le réseau libvirt default.
4. Clarifier l'écart entre l'adresse NIC NAT déclarée par OpenNebula pour VM8 (192.168.122.12) et le bail DHCP observé dans Mint (192.168.122.120).

### Priorité 2 — Confirmer la persistance VLAN

1. Effectuer un redémarrage contrôlé de one-node après l'activation des services systemd.
2. Vérifier que ens37 passe automatiquement UP.
3. Démarrer VM8 et vérifier que le bridge onebr-vlan100 reçoit 10.100.100.1/24.
4. Refaire le ping Mint → 10.100.100.1.
5. Si le projet exige un trunk externe, tester un chemin qui transporte réellement le VLAN 100. Si aucun équipement externe n'est disponible, indiquer clairement que seule la communication VM↔nœud est validée.

### Priorité 3 — Constituer les preuves

- Captures FireEdge et inventaire des VM.
- Sorties onehost show, onevnet list et onedatastore list.
- Capture du bureau Mint, des adresses IP et des tests Internet.
- Capture des interfaces ens37.100, onebr-vlan100, one-8-1 et résultats ping.
- Capture de l'état des services systemd.
- Capture de la session SSH ProxyJump.
- Relevé daté des ressources.

## 6. Livrables scolaires à préparer

1. Rapport technique final : architecture, installation, configuration, résultats, limites et conclusion.
2. Fiche de veille technologique P03 conforme à la consigne de l'enseignant.
3. Dépôt GitHub : README, guides, scripts non destructifs, modèles d'exemple et preuves non sensibles.
4. Vidéo courte de démonstration : FireEdge, VM Linux Mint, réseaux et tests réellement validés.
5. Vérification de la liste exacte des livrables exigés par l'enseignant.

## 7. Actions manuelles de l'équipe

- Réaliser les manipulations sur les deux serveurs et dans FireEdge.
- Fournir les captures d'écran réelles et datées.
- Effectuer le redémarrage contrôlé et confirmer les résultats.
- Réaliser la démonstration vidéo.
- Vérifier la conformité au barème et aux consignes de l'ESTI.

Les documents et scripts peuvent être préparés et mis à jour à distance, mais une capture, une manipulation graphique ou un test matériel doit être réalisé et observé dans le laboratoire.

## 8. Critères de clôture

- [x] Front-end et nœud KVM opérationnels au dernier relevé.
- [x] Trois VNET configurés.
- [x] Linux Mint VM8 active et accès Internet testé.
- [x] Accès SSH à Mint testé.
- [x] Communication VM8 ↔ bridge/nœud VLAN100 testée.
- [x] Services systemd de démarrage ens37 et d'adressage du bridge activés.
- [ ] Persistance VLAN confirmée après un redémarrage complet post-configuration.
- [ ] Cause de suppression de virbr0 identifiée et corrigée.
- [ ] Écart d'adressage NAT VM8 clarifié.
- [ ] Portée du VLAN externe validée ou explicitement limitée dans le rapport.
- [ ] Preuves datées rassemblées.
- [ ] Rapport final et vidéo prêts.

## 9. Conclusion

Le laboratoire OpenNebula est largement construit. Les tests NAT, DNS, SSH et la communication locale VLAN entre la VM Mint et le nœud KVM ont réussi. Les services systemd nécessaires à la persistance de ens37 et de l'adresse du bridge VLAN sont configurés. Le P03 ne doit toutefois être déclaré entièrement terminé qu'après le redémarrage de validation, la stabilisation du NAT, la clarification de l'adressage et la remise des preuves et livrables scolaires.
