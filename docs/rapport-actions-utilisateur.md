# Rapport de suivi du P03 — OpenNebula 7.2

**Projet :** P03 — Cloud privé et virtualisation avec OpenNebula  
**Formation :** L2 RSI — Cloud/virtualisation, ESTI  
**Dépôt :** Cloud-prive-et-virtualisation-avec-OpenNebula  
**Mise à jour :** 9 décembre 2026  
**Nature :** état d'avancement et plan de clôture ; ce document n'est pas encore le rapport final scolaire.

## 1. Résumé

Le socle du laboratoire est en place : Front-end OpenNebula 7.2, FireEdge, nœud KVM/libvirt, datastores et trois VNET. La VM Linux Mint ID 8 fonctionne, accède à Internet et est joignable en SSH depuis Windows via one-node. Le réseau Lab-VLAN100 relie la VM au bridge du nœud KVM et les pings dans ce segment ont réussi.

Deux limites techniques doivent rester visibles :
1. le bridge NAT `virbr0` a été supprimé/recréé pendant les manipulations ; le NAT fonctionne à nouveau, mais la cause de cette suppression et la persistance après redémarrage restent à corriger ;
2. le VLAN 100 a été testé entre la VM et le nœud KVM, mais le transport du VLAN au-delà du nœud / à travers VMware vers un trunk externe n'est pas démontré.

## 2. État des composants

| Élément | État au dernier relevé |
|---|---|
| one-front | Ubuntu Server 24.04, 2 Go, 192.168.137.135 |
| one-node | Ubuntu Server 24.04, 4 Go, 2 vCPU, 192.168.137.136 |
| OpenNebula | 7.2.0 |
| FireEdge | TCP 2616 |
| KVM/libvirt | Fonctionnel ; hôte MONITORED |
| Datastores | IDs 0, 1, 2 |
| Lab-NAT | READY ; tests Internet et DNS Mint réussis |
| Lab-ISOLATED | READY |
| Lab-VLAN100 | READY ; VM8 reliée au bridge ; ping VM ↔ nœud réussi |
| VM5 lubuntu-01 | POWEROFF ; à préserver |
| VM7 lubuntu-02 | UNDEPLOYED ; à préserver |
| VM8 linuxmint-01 | RUNNING ; accès Internet et SSH testés |

## 3. Ressources

Dernier relevé OpenNebula du nœud :
- mémoire totale : 3,8 Go ; mémoire allouée : 3 Go ;
- CPU total : 200 ; CPU alloué : 200/200 ;
- datastore système : environ 17,8 Go libres.

Ne pas augmenter les ressources VMware et ne pas créer d'autre VM avant d'avoir vérifié la capacité. VM5 et VM7 ainsi que leurs disques/snapshot doivent être préservés.

## 4. Travail déjà réalisé

- Déploiement du Front-end OpenNebula 7.2 et FireEdge.
- Installation et rattachement du nœud KVM.
- Mise en place des datastores system/default/files.
- Création des VNET Lab-NAT, Lab-ISOLATED et Lab-VLAN100.
- Installation et démarrage de Linux Mint XFCE dans VM8.
- Restauration de la passerelle NAT ; tests ping passerelle, IP externe et DNS réussis.
- Activation de l'autostart du réseau libvirt `default`.
- Configuration de la NIC VLAN de Mint et vérification du bridge/ports en forwarding.
- Ping VM ↔ nœud sur le segment VLAN100.
- Connexion SSH depuis Windows vers Mint en utilisant one-node comme bastion.

## 5. Actions techniques restantes

### Priorité 1 — Stabiliser le NAT

1. Identifier pourquoi `virbr0` a été supprimé/recréé.
2. Corriger la source de suppression sans interrompre les VM ni modifier `ens33`.
3. Vérifier que `virbr0` et `192.168.122.1/24` persistent après un redémarrage contrôlé.
4. Vérifier l'écart entre la NIC NAT déclarée par OpenNebula (`192.168.122.12`) et l'adresse DHCP observée dans Mint (`192.168.122.120`).

### Priorité 2 — Définir la portée VLAN

1. Conserver les preuves actuelles du chemin VM8 ↔ bridge/nœud.
2. Si les ressources le permettent, utiliser une VM de test indépendante pour tester la communication entre deux VM du même VLAN.
3. Pour démontrer un trunk externe, utiliser un chemin ou équipement qui transporte réellement le VLAN 100 et observer les tags 802.1Q.
4. Si aucun équipement externe n'est disponible, documenter clairement la limite : validation locale VM ↔ nœud, pas de trunk physique.

Ne pas modifier VM5 ou VM7 pour ces tests sans accord explicite.

### Priorité 3 — Finaliser les preuves

- Captures FireEdge et inventaire des VM.
- Sorties `onehost show`, `onevnet list`, `onedatastore list`.
- Capture du bureau Mint, adresse IP et tests Internet.
- Capture des interfaces `ens37.100`, `onebr-vlan100`, `one-8-1` et résultats ping.
- Capture de la session SSH ProxyJump.
- Relevé daté des ressources.

## 6. Livrables scolaires à préparer

1. Rapport technique final : architecture, installation, configuration, résultats, limites et conclusion.
2. Fiche de veille technologique P03, en cohérence avec la consigne de l'enseignant.
3. Dépôt GitHub : README, guides, scripts non destructifs, modèles d'exemple et preuves non sensibles.
4. Vidéo courte de démonstration : FireEdge, VM Linux Mint, réseaux et tests effectivement validés.
5. Vérification finale de la liste exacte des livrables exigés par l'enseignant.

## 7. Actions manuelles de l'équipe

- Réaliser les opérations sur les deux serveurs et dans FireEdge.
- Fournir les captures d'écran réelles et datées.
- Effectuer tout redémarrage contrôlé et confirmer le résultat.
- Réaliser la démonstration vidéo.
- Vérifier la conformité au barème et aux consignes de l'ESTI.

ChatGPT peut préparer et mettre à jour les documents, scripts de contrôle et modèles, puis analyser les résultats communiqués. Il ne peut pas certifier un test matériel ou graphique qui n'a pas été observé.

## 8. Critères de clôture

- [x] Front-end et nœud KVM opérationnels au dernier relevé.
- [x] Trois VNET présents et READY au dernier relevé.
- [x] Linux Mint VM8 active, Internet testé.
- [x] Accès SSH à Mint testé.
- [x] Communication VM8 ↔ bridge/nœud VLAN100 testée.
- [ ] Cause de suppression de virbr0 corrigée et persistance vérifiée.
- [ ] Écart d'adressage NAT VM8 clarifié.
- [ ] Portée du VLAN externe validée ou explicitement limitée dans le rapport.
- [ ] Preuves datées rassemblées.
- [ ] Rapport final et vidéo prêts.

## 9. Conclusion

Le laboratoire OpenNebula est largement construit et plusieurs scénarios pratiques sont fonctionnels. Le dépôt contient désormais une documentation cohérente avec les résultats observés. Le P03 ne doit toutefois être déclaré entièrement terminé qu'après la stabilisation du NAT, la clarification de l'adressage, la définition de la portée VLAN et la remise des preuves et livrables scolaires.
