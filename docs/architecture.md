# Architecture du laboratoire OpenNebula

## 1. Vue d'ensemble

Le laboratoire P03 met en œuvre un cloud privé OpenNebula 7.2 sur deux machines virtuelles Ubuntu Server hébergées par VMware Workstation :

- **one-front** : Front-end OpenNebula et interface FireEdge.
- **one-node** : hyperviseur KVM/libvirt qui exécute les VM clientes.

Le PC physique héberge VMware Workstation. Les ressources allouées aux deux machines VMware sont conservées à leur niveau actuel.

## 2. Schéma logique

```mermaid
flowchart TB
    PC["PC physique Windows + VMware Workstation"]
    subgraph VMW["VMware Workstation"]
      FRONT["one-front · Ubuntu 24.04<br/>192.168.137.135 · 2 Go"]
      NODE["one-node · Ubuntu 24.04<br/>192.168.137.136 · 4 Go · 2 vCPU"]
      subgraph GUESTS["Invités OpenNebula / KVM"]
        VM5["VM5 lubuntu-01<br/>1 vCPU · 2 Go · POWEROFF"]
        VM7["VM7 lubuntu-02<br/>1 vCPU · 1 Go · UNDEPLOYED"]
        VM8["VM8 linuxmint-01<br/>Mint 22.3 XFCE · 1 vCPU · 1 Go · RUNNING"]
      end
      NODE --> GUESTS
    end
    PC --> VMW
    FRONT <-->|"Gestion / SSH · VMnet8"| NODE
    FRONT -->|"FireEdge TCP 2616"| ADMIN["Navigateur d'administration"]
```

Les états des VM sont ceux confirmés le 10 décembre 2026. VM5 et VM7 sont conservées ; ne pas les supprimer.

## 3. Machines VMware

| Machine | Fonction | Système | Adresse de gestion | Ressources |
|---|---|---|---|---|
| one-front | Front-end OpenNebula | Ubuntu Server 24.04 | 192.168.137.135/24 | 2 Go RAM |
| one-node | Hyperviseur KVM | Ubuntu Server 24.04 | 192.168.137.136/24 | 4 Go RAM, 2 vCPU |

Le réseau de gestion utilise VMware VMnet8 NAT, sous-réseau `192.168.137.0/24`, passerelle VMware `192.168.137.2`.

Sur one-node, `ens33` porte `192.168.137.136/24` et assure la communication avec le Front-end. Ne pas modifier cette interface pendant les manipulations VLAN.

## 4. Réseaux VMware et interfaces du nœud

| Réseau VMware | Type | Utilisation |
|---|---|---|
| VMnet8 | NAT | Gestion des serveurs VMware |
| VMnet1 | Host-only, `192.168.100.0/24` | Lien Host-only entre Windows (`192.168.100.2`) et `ens37` sur one-node |

| Interface one-node | Configuration | Rôle |
|---|---|---|
| ens33 | 192.168.137.136/24 | Gestion Front-end/nœud |
| ens37 | `192.168.100.10/24` | Lien Host-only VMnet1 et interface parent VLAN 802.1Q |

Le service `ens37-up.service` active `ens37` et applique `192.168.100.10/24` au démarrage. Après arrêt complet puis redémarrage du PC, le service était actif (exited) et `ens37` était UP. Le transfert IPv4 est configuré de façon persistante via `/etc/sysctl.d/99-opennebula-routing.conf` (`net.ipv4.ip_forward=1`).

## 5. Réseaux virtuels OpenNebula

### 5.1. Lab-NAT — VNET ID 0

| Paramètre | Valeur |
|---|---|
| Pilote | bridge |
| Bridge | virbr0 |
| Réseau | 192.168.122.0/24 |
| Passerelle | 192.168.122.1 |
| Pool | 192.168.122.10–192.168.122.49 |

Depuis Mint, les pings vers la passerelle, `8.8.8.8` et `google.com` ont réussi après redémarrage complet. Le réseau libvirt default était actif, persistant et en autostart. Une suppression antérieure de virbr0 a été observée dans les journaux ; sa cause reste à identifier.

OpenNebula affiche `192.168.122.12` pour la NIC NAT de VM8, alors que Mint a reçu le bail DHCP `192.168.122.120`. Cet écart reste à clarifier.

### 5.2. Lab-ISOLATED — VNET ID 1

| Paramètre | Valeur |
|---|---|
| Pilote | bridge |
| Bridge | virbr1 |
| Réseau | 192.168.123.0/24 |
| Passerelle déclarée | 192.168.123.1 |
| Pool | 192.168.123.10–192.168.123.50 |

VM7 a précédemment utilisé `192.168.123.10`. Elle est actuellement UNDEPLOYED ; un test final du réseau isolé reste à consigner.

### 5.3. Lab-VLAN100 — VNET ID 2

| Paramètre | Valeur |
|---|---|
| Pilote | 802.1Q |
| Bridge | onebr-vlan100 |
| Interface parent | ens37 |
| VLAN ID | 100 |
| Réseau | 10.100.100.0/24 |
| Pool | 10.100.100.10–10.100.100.50 |

VM8 Linux Mint utilise `10.100.100.10/24`. Le bridge `onebr-vlan100` reçoit `10.100.100.1/24` via `onebr-vlan100-address.service`.

Deux services systemd sont actifs après redémarrage complet :
- `ens37-up.service` : active l'interface parent au démarrage ;
- `onebr-vlan100-address.service` : surveille l'apparition du bridge et réapplique son adresse IPv4.

Le ping Mint vers `10.100.100.1` a réussi avec 4/4 réponses après le redémarrage complet. Le 10 décembre, Windows (`192.168.100.2`) a également pingé `one-node` (`192.168.100.10`), la passerelle VLAN (`10.100.100.1`) et Mint (`10.100.100.10`) avec 4/4 réponses par routage IP. Une capture `tcpdump` a confirmé des trames 802.1Q VLAN 100 sur `ens37`. Les routes Windows et Mint ont été enregistrées comme persistantes, mais leur restauration au prochain redémarrage reste à vérifier. Ce routage ne prouve pas un trunk jusqu'à l'adaptateur VMnet1 de Windows ; cette réception de trames taguées n'a pas été capturée.

## 6. Machines virtuelles clientes

| ID | Nom | Système | CPU | RAM | État au 10/12/2026 |
|---:|---|---|---:|---:|---|
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop (Cinnamon) | 1 vCPU | 2 Go | POWEROFF |
| 7 | lubuntu-02 | VM Linux de test | 1 vCPU | 1 Go | UNDEPLOYED |
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | RUNNING |

VM8 possède une NIC Lab-NAT et une NIC Lab-VLAN100. L'accès Internet, le DNS, le ping vers le bridge VLAN et SSH ont été testés.

## 7. Services et points d'accès

| Élément | Emplacement | Information |
|---|---|---|
| OpenNebula Front-end | one-front | Gestion du cloud, TCP 2633 |
| FireEdge | one-front | http://192.168.137.135:2616 |
| KVM/libvirt | one-node | Exécution des VM |
| SSH | Front-end / nœud / VM | Administration et accès distant |

## 8. Stockage OpenNebula

| ID | Nom | Type |
|---:|---|---|
| 0 | system | SYSTEM |
| 1 | default | IMAGE |
| 2 | files | FILES |

## 9. Points restant à traiter

- [ ] Identifier et corriger la suppression antérieure de virbr0.
- [ ] Clarifier l'écart entre l'adresse NAT OpenNebula (.12) et le bail DHCP Mint (.120).
- [ ] Réaliser un test Lab-ISOLATED documenté.
- [ ] Tester le trunk VLAN externe si requis par le sujet et si le réseau matériel le permet.
- [ ] Ajouter les captures et livrables scolaires réels.

*Les résultats sont décrits selon les observations disponibles au 10 décembre 2026. Les éléments non testés de bout en bout restent signalés.*
