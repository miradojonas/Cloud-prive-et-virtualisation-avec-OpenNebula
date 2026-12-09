# Tests, résultats et preuves

**Date de mise à jour : 9 décembre 2026**

## 1. Matrice de validation

| Domaine | Résultat observé | Statut |
|---|---|---|
| OpenNebula Front-end | Version 7.2.0 | Validé |
| FireEdge | Interface configurée sur TCP 2616 | Configuré |
| Nœud KVM | one-node enregistré et monitoré | Validé |
| Datastores | IDs 0, 1 et 2 présents | Validé |
| Lab-NAT | Ping passerelle, IP externe et DNS depuis Mint réussis | Validé au moment du test |
| Lab-ISOLATED | VNET configuré | Tests finaux à refaire |
| Lab-VLAN100 | VM8 ↔ bridge/nœud ; ping 4/4 après service systemd | Validé localement |
| Linux Mint VM8 | Démarrage, accès Internet et interface VLAN configurés | Validé pour les fonctions testées |
| SSH Windows → Mint via one-node | Session ouverte avec ProxyJump | Validé |
| Activation automatique de ens37 | ens37-up.service activé | Configuré ; redémarrage à confirmer |
| Adresse automatique du bridge VLAN | onebr-vlan100-address.service activé ; 10.100.100.1/24 visible | Configuré et test ping réussi |
| NAT après redémarrage | virbr0 et réseau libvirt default présents après redémarrage contrôlé | Fonctionnel ; cause d'une suppression antérieure à corriger |
| VLAN jusqu'à un trunk externe | Aucun test externe concluant | Non démontré |
| Rapport et vidéo finaux | À préparer | À faire |

## 2. Inventaire des VM au dernier relevé

| ID | Nom | État | CPU | RAM |
|---:|---|---|---:|---:|
| 8 | linuxmint-01 | RUNNING | 1 | 1024 Mo |
| 7 | lubuntu-02 | UNDEPLOYED | 1 | 1024 Mo |
| 5 | lubuntu-01 | POWEROFF | 1 | 2 Go |

VM5 et VM7 doivent être préservées. Ne pas les supprimer ou modifier sans autorisation explicite.

## 3. Ressources au dernier relevé

Sur one-node, OpenNebula indiquait :
- RAM totale : environ 3,8 Go ; allouée : 3 Go.
- CPU total : 200 ; alloué : 200 (100 %).
- Datastore système : environ 17,8 Go libres selon le dernier relevé disponible.

Éviter toute nouvelle VM avant une nouvelle mesure. Ne pas augmenter les ressources VMware.

## 4. Tests réseau réalisés

### NAT depuis Linux Mint

Commandes exécutées avec succès :

~~~bash
ping -c 4 192.168.122.1
ping -c 4 8.8.8.8
ping -c 4 google.com
~~~

Tous les paquets ont été reçus lors des tests. Cela valide la passerelle, la connectivité IP externe et la résolution DNS au moment de l'essai.

Après le redémarrage contrôlé de one-node, le réseau libvirt default était actif, persistant et en autostart ; virbr0 possédait 192.168.122.1/24.

**Réserve :** les journaux avaient montré la suppression de virbr0 par un processus oneadmin. La cause n'est pas encore identifiée. OpenNebula affiche aussi 192.168.122.12 pour la NIC0 de VM8 alors qu'un bail DHCP 192.168.122.120 a été observé dans Mint.

### VLAN100 entre Mint et one-node

Sur one-node, onebr-vlan100 et ens37.100 ont été observés UP. Les ports ens37.100 et one-8-1 ont été observés en forwarding sur le bridge.

Adresses utilisées :
- one-node / bridge : 10.100.100.1/24 ;
- Linux Mint VM8 : 10.100.100.10/24.

Résultats :
- one-node vers 10.100.100.10 : 4/4 reçus lors du test précédent ;
- Mint vers 10.100.100.1 après activation de la surveillance systemd : 4/4 reçus.

L'adresse 10.100.100.1 est appliquée par le service onebr-vlan100-address.service. Ce résultat valide le chemin VM ↔ bridge/nœud KVM. Il ne prouve pas le transport du VLAN vers un équipement externe ou un trunk physique.

### Persistance systemd du VLAN

Sur one-node, les unités suivantes ont été créées et activées :
- ens37-up.service : activation de l'interface ens37 au démarrage ;
- onebr-vlan100-address.service : vérification périodique du bridge et réapplication de 10.100.100.1/24.

Le ping 4/4 a été réussi avec le service activé. Il reste à faire un redémarrage contrôlé après cette configuration pour confirmer la persistance complète.

### SSH vers Mint

Connexion réussie depuis Windows via le bastion one-node :

~~~powershell
ssh -J mirado@192.168.137.136 mirado@10.100.100.10
~~~

## 5. Vérifications restantes

- [ ] Redémarrer one-node de façon contrôlée et vérifier l'activation automatique de ens37.
- [ ] Démarrer VM8 et vérifier que le bridge VLAN reçoit automatiquement 10.100.100.1/24.
- [ ] Identifier et corriger la cause de suppression de virbr0.
- [ ] Clarifier l'écart entre l'adresse NAT .12 déclarée par OpenNebula et le bail .120 observé dans Mint.
- [ ] Refaire un test Lab-ISOLATED documenté.
- [ ] Démontrer l'isolation entre réseaux avec des VM de test, uniquement si les ressources le permettent.
- [ ] Ne déclarer un trunk externe VLAN que si un chemin externe transporte réellement les tags 802.1Q.
- [ ] Capturer FireEdge, inventaire, réseaux, interfaces, pings et ressources avec date et légende.
- [ ] Préparer le rapport et la vidéo selon la consigne de l'enseignant.

## 6. Convention de preuves

Captures locales à placer dans preuves/ (dossier ignoré par Git) :
- 01-fireedge.png
- 02-onehost.png
- 03-datastores.png
- 04-vnets.png
- 05-vm-list.png
- 06-mint-desktop.png
- 07-nat-ping.png
- 08-vlan-bridge.png
- 09-vlan-ping.png
- 10-ssh-proxyjump.png
- 11-resource-usage.png
- 12-systemd-vlan-services.png

Pour chaque capture, noter la date, la machine et ce qu'elle démontre. Ne pas publier de secrets ou d'informations d'authentification.

## 7. Règle de rédaction

- **Validé** : résultat réellement observé.
- **Configuré** : objet ou service en place, persistance complète pas encore démontrée.
- **À finaliser** : correctif ou test restant.
- **Non démontré** : ne pas conclure au-delà des preuves disponibles.
