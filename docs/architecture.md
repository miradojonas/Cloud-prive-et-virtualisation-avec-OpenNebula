# Architecture du laboratoire OpenNebula

## 1. Vue d'ensemble

Le laboratoire met en œuvre un cloud privé OpenNebula 7.2 sur deux machines virtuelles Ubuntu Server hébergées par VMware Workstation :

- **one-front** : Front-end OpenNebula, gestion des ressources et interface FireEdge.
- **one-node** : hyperviseur KVM/libvirt qui exécute les machines virtuelles clientes.

Le PC physique héberge VMware Workstation. Les ressources des deux machines VMware sont volontairement conservées à leur niveau actuel.

## 2. Schéma logique

```mermaid
flowchart TB
    PC["PC physique<br/>Windows + VMware Workstation"]

    subgraph VMWARE["VMware Workstation"]
        FRONT["one-front<br/>Ubuntu Server 24.04<br/>192.168.137.135<br/>2 Go RAM"]
        NODE["one-node<br/>Ubuntu Server 24.04<br/>192.168.137.136<br/>4 Go RAM · 2 vCPU"]

        subgraph GUESTS["Machines virtuelles gérées par OpenNebula / KVM"]
            VM5["lubuntu-01 · ID 5<br/>1 vCPU · 2 Go<br/>POWEROFF"]
            VM7["lubuntu-02 · ID 7<br/>1 vCPU · 1 Go<br/>UNDEPLOYED"]
            VM8["linuxmint-01 · ID 8<br/>1 vCPU · 1 Go<br/>installation à confirmer"]
        end
        NODE --> GUESTS
    end

    PC --> VMWARE
    FRONT <-->|"Gestion OpenNebula / SSH<br/>VMnet8 · NAT"| NODE
    FRONT -->|"Administration Web<br/>FireEdge : TCP 2616"| ADMIN["Navigateur d'administration"]
```

Le schéma représente les rôles et les liens logiques. Il ne signifie pas que tous les invités sont actuellement démarrés.

## 3. Machines VMware

| Machine | Fonction | Système | Adresse de gestion | Ressources |
|---|---|---|---|---|
| one-front | Front-end OpenNebula | Ubuntu Server 24.04 | `192.168.137.135/24` | 2 Go RAM |
| one-node | Hyperviseur KVM | Ubuntu Server 24.04 | `192.168.137.136/24` | 4 Go RAM, 2 vCPU |

Le réseau de gestion utilise VMware **VMnet8 (NAT)**, sous-réseau `192.168.137.0/24`, avec la passerelle VMware `192.168.137.2`.

Sur `one-node`, l'interface `ens33` porte l'adresse de gestion `192.168.137.136/24`. Elle assure la communication avec le Front-end et ne doit pas être reconfigurée pendant les manipulations VLAN.

## 4. Réseaux VMware et interfaces du nœud

| Réseau VMware | Type | Sous-réseau | Utilisation |
|---|---|---|---|
| VMnet8 | NAT | `192.168.137.0/24` | Gestion des serveurs VMware et accès réseau |
| VMnet1 | Host-only | `192.168.100.0/24` | Interface secondaire réservée aux expérimentations VLAN |

Interfaces réseau de `one-node` :

| Interface | Réseau associé | Configuration connue | Rôle |
|---|---|---|---|
| `ens33` | VMnet8 | `192.168.137.136/24` | Gestion et communication Front-end/nœud |
| `ens37` | VMnet1 | Pas d'adresse IPv4 configurée | Support prévu pour les tests 802.1Q |

La présence de `ens37` et la possibilité de créer localement une interface VLAN Linux ne prouvent pas à elles seules que les trames VLAN traversent l'ensemble du réseau VMware. Ce point reste à tester.

## 5. Réseaux virtuels OpenNebula

Les réseaux virtuels sont définis dans OpenNebula et mis en œuvre sur le nœud KVM.

### 5.1. Lab-NAT — VNET ID 0

| Paramètre | Valeur |
|---|---|
| Pilote réseau | `bridge` |
| Bridge Linux | `virbr0` |
| Réseau | `192.168.122.0/24` |
| Passerelle | `192.168.122.1` |
| Pool d'adresses | `192.168.122.10–192.168.122.49` |

Ce réseau est utilisé par les machines virtuelles pour les essais de connectivité NAT.

### 5.2. Lab-ISOLATED — VNET ID 1

| Paramètre | Valeur |
|---|---|
| Pilote réseau | `bridge` |
| Bridge Linux | `virbr1` |
| Réseau | `192.168.123.0/24` |
| Passerelle configurée | `192.168.123.1` |
| Pool d'adresses | `192.168.123.10–192.168.123.50` |

Ce réseau sert aux essais de communication sur un segment séparé. La VM `lubuntu-02` a précédemment utilisé l'adresse `192.168.123.10` sur ce réseau.

### 5.3. Lab-VLAN100 — VNET ID 2

| Paramètre | Valeur |
|---|---|
| Pilote réseau | `802.1Q` |
| Bridge prévu | `onebr-vlan100` |
| Type de bridge | `linux` |
| Interface physique de référence | `ens37` |
| VLAN ID | `100` |
| Réseau IP | `10.100.100.0/24` |
| Pool d'adresses | `10.100.100.10–10.100.100.50` |

Le réseau est enregistré dans OpenNebula et son état a été observé à `READY`. Le pilote 802.1Q est présent dans `/var/tmp/one/vnm/802.1Q/`.

**Limite actuelle :** la création du réseau dans OpenNebula ne valide pas encore son fonctionnement de bout en bout. Il reste à déployer une VM sur ce VNET, vérifier la création des interfaces/bridges attendus, puis tester l'adressage et le transport des trames VLAN.

## 6. Machines virtuelles clientes

| ID | Nom | Système / usage | CPU | RAM | État documenté |
|---|---|---|---:|---:|---|
| 5 | `lubuntu-01` | Ubuntu 24.04 Desktop (environnement Cinnamon) | 1 vCPU | 2 Go | `POWEROFF` |
| 7 | `lubuntu-02` | VM de test Lubuntu | 1 vCPU | 1 Go | `UNDEPLOYED` |
| 8 | `linuxmint-01` | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | Démarrée ; installation à confirmer |

Les états sont ceux relevés lors de la dernière mise à jour de la documentation et peuvent changer. La mise en état `UNDEPLOYED` de la VM 7 a été effectuée pour libérer les ressources de l'hyperviseur ; sa définition et ses données sont conservées.

## 7. Services et points d'accès

| Élément | Emplacement | Information |
|---|---|---|
| OpenNebula Front-end | `one-front` | Gestion du cloud, service sur TCP 2633 |
| FireEdge | `one-front` | Interface Web : `http://192.168.137.135:2616` |
| KVM/libvirt | `one-node` | Exécution des machines virtuelles |
| SSH | Entre Front-end et nœud | Communication d'administration avec `oneadmin` |

## 8. Stockage OpenNebula

Les datastores connus dans le laboratoire sont :

| ID | Nom | Type |
|---|---|---|
| 0 | `system` | SYSTEM |
| 1 | `default` | IMAGE |
| 2 | `files` | FILES |

Ils permettent respectivement la gestion des disques des VM en exécution, le stockage des images et le stockage des fichiers.

## 9. Vérifications à effectuer pour finaliser l'architecture

- [ ] Confirmer l'installation de Linux Mint dans la VM ID 8 et son accès graphique.
- [ ] Confirmer la connectivité de la VM Linux Mint sur Lab-NAT.
- [ ] Attacher une VM de test à Lab-VLAN100.
- [ ] Observer la création effective de `onebr-vlan100` et des interfaces VLAN attendues.
- [ ] Vérifier l'adressage dans `10.100.100.0/24`.
- [ ] Tester la connectivité entre deux VM sur le VLAN et l'isolation avec les autres réseaux.
- [ ] Déterminer si les trames 802.1Q sont transportées correctement par la configuration VMware retenue.

---

*Document de travail : les états et tests sont indiqués selon les observations disponibles. Les éléments non testés de bout en bout sont explicitement signalés comme restant à valider.*
