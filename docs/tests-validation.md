# Tests, résultats et preuves

Date de mise à jour : 9 décembre 2026.

## 1. Matrice d'état

| Domaine | Résultat observé | Statut |
|---|---|---|
| OpenNebula Front-end 7.2 | Version 7.2.0 utilisée | Validé |
| FireEdge | Interface configurée sur TCP 2616 | Configuré |
| Nœud KVM | one-node MONITORED dans OpenNebula | Validé |
| Datastores | IDs 0, 1, 2 présents | Validé |
| VNET Lab-NAT | READY ; ping passerelle, IP externe et DNS depuis Mint réussis | Validé, persistance à vérifier |
| VNET Lab-ISOLATED | READY | Configuré ; tests finaux à refaire |
| VNET Lab-VLAN100 | READY ; bridge, sous-interface et NIC VM visibles | Validé entre VM et nœud |
| Linux Mint VM8 | RUNNING ; réseau et SSH testés | Validé pour les fonctions testées |
| SSH Windows → Mint via one-node | Session ouverte avec ProxyJump | Validé |
| Persistance NAT après redémarrage | Non démontrée ; virbr0 a été supprimé/recréé | À finaliser |
| VLAN jusqu'à un trunk externe | Non démontré | Hors validation actuelle |
| Rapport et vidéo finaux | À préparer | À faire |

## 2. Inventaire VM au dernier relevé

Sortie `onevm list` du 9 décembre 2026 :

| ID | Nom | État | CPU | RAM |
|---:|---|---|---:|---:|
| 8 | linuxmint-01 | RUNNING | 1 | 1024 Mo |
| 7 | lubuntu-02 | UNDEPLOYED | 1 | 1024 Mo |
| 5 | lubuntu-01 | POWEROFF | 1 | 2 Go |

VM5 et VM7 sont à préserver. Ne pas les supprimer ou modifier sans autorisation.

## 3. Ressources au dernier relevé

Sur one-node, OpenNebula indiquait :
- RAM totale : 3,8 Go ; allouée : 3 Go.
- CPU total : 200 ; alloué : 200 (100 %).
- Datastore système : environ 17,8 Go libres.

Ne pas lancer d'instanciation supplémentaire avant une nouvelle mesure et une libération autorisée des ressources.

## 4. Tests réseau observés

### NAT depuis Linux Mint

Les commandes suivantes ont été exécutées avec succès :
```bash
ping -c 4 192.168.122.1
ping -c 4 8.8.8.8
ping -c 4 google.com
```

Résultat rapporté : tous les paquets reçus. Cela valide la passerelle, la connectivité IP externe et la résolution DNS au moment du test.

### VLAN100 entre Mint et one-node

Observations sur one-node :
```bash
ip -br link show onebr-vlan100
ip -br link show ens37.100
bridge link show master onebr-vlan100
```

Résultat : bridge et interface VLAN UP ; `ens37.100` et `one-8-1` en état forwarding sur `onebr-vlan100`.

Tests de ping :
- one-node → `10.100.100.10` : 4/4 reçus ;
- Linux Mint → `10.100.100.1` : 4/4 reçus.

L'adresse `10.100.100.1/24` avait été ajoutée manuellement au bridge pour ce test. Le test valide le chemin VM ↔ bridge/nœud, pas le transport VLAN vers un équipement externe.

### SSH vers Mint

Connexion réussie depuis Windows via le bastion one-node :
```powershell
ssh -J mirado@192.168.137.136 mirado@10.100.100.10
```

## 5. Vérifications encore nécessaires

- [ ] Confirmer que Mint démarre depuis son disque sans dépendre de l'ISO.
- [ ] Vérifier l'adresse NAT déclarée par OpenNebula (.12) par rapport à l'adresse DHCP observée dans Mint (.120).
- [ ] Corriger la cause de suppression de `virbr0` et valider la persistance après redémarrage.
- [ ] Refaire un test Lab-ISOLATED documenté.
- [ ] Démontrer l'isolation entre réseaux avec des VM de test, si les ressources le permettent.
- [ ] Ne déclarer un trunk externe VLAN que si un équipement/chemin externe transporte effectivement les tags 802.1Q.
- [ ] Capturer FireEdge, inventaire, réseaux, interfaces, pings et ressources avec date et légende.
- [ ] Préparer le rapport et la vidéo selon la consigne de l'enseignant.

## 6. Convention de preuves

Captures locales à placer dans `preuves/` (ce dossier est ignoré par Git) :
- `01-fireedge.png`
- `02-onehost.png`
- `03-datastores.png`
- `04-vnets.png`
- `05-vm-list.png`
- `06-mint-desktop.png`
- `07-nat-ping.png`
- `08-vlan-bridge.png`
- `09-vlan-ping.png`
- `10-ssh-proxyjump.png`
- `11-resource-usage.png`

Pour chaque capture, noter la date, la machine et ce qu'elle démontre.

## 7. Règle de rédaction

- **Validé** : résultat réellement observé.
- **Configuré** : objet présent, fonctionnement complet non démontré.
- **À finaliser** : correctif ou test restant.
- **Non démontré** : ne pas conclure au-delà des preuves disponibles.
