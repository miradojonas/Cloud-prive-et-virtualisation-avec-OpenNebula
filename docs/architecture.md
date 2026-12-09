# Architecture du laboratoire OpenNebula

## 1. Vue d'ensemble

Le laboratoire met en œuvre un cloud privé OpenNebula 7.2 sur deux machines virtuelles Ubuntu Server hébergées par VMware Workstation :

- **one-front** : Front-end OpenNebula, gestion des ressources et interface FireEdge.
- **one-node** : hyperviseur KVM/libvirt qui exécute les machines virtuelles clientes.

Le PC physique héberge VMware Workstation. Les ressources des deux machines VMware sont conservées à leur niveau actuel.

## 2. Schéma logique

~~~mermaid
flowchart TB
    PC["PC physique<br/>Windows + VMware Workstation"]
    subgraph VMWARE["VMware Workstation"]
        FRONT["one-front<br/>Ubuntu Server 24.04<br/>192.168.137.135<br/>2 Go RAM"]
        NODE["one-node<br/>Ubuntu Server 24.04<br/>192.168.137.136<br/>4 Go RAM · 2 vCPU"]
        subgraph GUESTS["Invités OpenNebula / KVM"]
            VM5["lubuntu-01 · ID 5<br/>1 vCPU · 2 Go<br/>POWEROFF"]
            VM7["lubuntu-02 · ID 7<br/>1 vCPU · 1 Go<br/>UNDEPLOYED"]
            VM8["linuxmint-01 · ID 8<br/>Linux Mint 22.3 XFCE<br/>1 vCPU · 1 Go<br/>RUNNING"]
        end
        NODE --> GUESTS
    end
    PC --> VMWARE
    FRONT <-->|"Gestion / SSH · VMnet8"| NODE
    FRONT -->|"FireEdge TCP 2616"| ADMIN["Navigateur d'administration"]
~~~

Le schéma représente les rôles logiques et ne signifie pas que tous les invités sont démarrés. VM5 et VM7 sont conservées ; ne pas les supprimer.

## 3. Machines VMware

| Machine | Fonction | Système | Adresse de gestion | Ressources |
|---|---|---|---|---|
| one-front | Front-end OpenNebula | Ubuntu Server 24.04 | 192.168.137.135/24 | 2 Go RAM |
| one-node | Hyperviseur KVM | Ubuntu Server 24.04 | 192.168.137.136/24 | 4 Go RAM, 2 vCPU |

Le réseau de gestion utilise VMware VMnet8 NAT, sous-réseau 192.168.137.0/24, passerelle VMware 192.168.137.2.

Sur one-node, ens33 porte 192.168.137.136/24 et assure la communication avec le Front-end. Ne pas modifier cette interface pendant les manipulations VLAN.

## 4. Réseaux VMware et interfaces du nœud

| Réseau VMware | Type | Sous-réseau | Utilisation |
|---|---|---|---|
| VMnet8 | NAT | 192.168.137.0/24 | Gestion des serveurs VMware |
| VMnet1 | Host-only | 192.168.100.0/24 | Interface secondaire utilisée pour l'expérimentation VLAN |

| Interface one-node | Configuration | Rôle |
|---|---|---|
| ens33 | 192.168.137.136/24 | Gestion Front-end/nœud |
| ens37 | Pas d'IPv4 | Parent VLAN 802.1Q |

Le service systemd ens37-up.service est activé pour mettre ens37 en état UP au démarrage. Cette activation est configurée ; sa validation après un redémarrage post-configuration reste à faire.

## 5. Réseaux virtuels OpenNebula

### 5.1. Lab-NAT — VNET ID 0

| Paramètre | Valeur |
|---|---|
| Pilote | bridge |
| Bridge | virbr0 |
| Réseau | 192.168.122.0/24 |
| Passerelle | 192.168.122.1 |
| Pool | 192.168.122.10–192.168.122.49 |

Les tests passerelle, Internet et DNS depuis Linux Mint ont réussi. Le réseau libvirt default est actif, persistant et en autostart après le redémarrage contrôlé. Une suppression antérieure de virbr0 par un processus oneadmin a toutefois été observée dans les journaux ; sa cause doit encore être corrigée.

### 5.2. Lab-ISOLATED — VNET ID 1

| Paramètre | Valeur |
|---|---|
| Pilote | bridge |
| Bridge | virbr1 |
| Réseau | 192.168.123.0/24 |
| Passerelle déclarée | 192.168.123.1 |
| Pool | 192.168.123.10–192.168.123.50 |

La VM7 a précédemment utilisé 192.168.123.10. Elle est actuellement UNDEPLOYED.

### 5.3. Lab-VLAN100 — VNET ID 2

| Paramètre | Valeur |
|---|---|
| Pilote | 802.1Q |
| Bridge | onebr-vlan100 |
| Interface physique | ens37 |
| VLAN ID | 100 |
| Réseau IP | 10.100.100.0/24 |
| Pool | 10.100.100.10–10.100.100.50 |

La VM8 Linux Mint est reliée au VNET avec l'adresse 10.100.100.10/24. Le bridge onebr-vlan100 reçoit 10.100.100.1/24 via le service onebr-vlan100-address.service, activé sur one-node. Ce service vérifie périodiquement l'existence du bridge et réapplique l'adresse lorsqu'il est présent.

Le ping entre Mint et 10.100.100.1 a réussi avec 4/4 paquets. La communication VM↔bridge/nœud est donc validée. Le transport du VLAN 100 au-delà du nœud, à travers VMware vers un trunk externe, n'est pas démontré.

## 6. Machines virtuelles clientes

| ID | Nom | Système / usage | CPU | RAM | Dernier état connu |
|---:|---|---|---:|---:|---|
| 5 | lubuntu-01 | Ubuntu 24.04 Desktop (environnement Cinnamon) | 1 vCPU | 2 Go | POWEROFF |
| 7 | lubuntu-02 | VM de test Linux | 1 vCPU | 1 Go | UNDEPLOYED |
| 8 | linuxmint-01 | Linux Mint 22.3 XFCE | 1 vCPU | 1 Go | RUNNING |

La VM8 possède une NIC Lab-NAT et une NIC Lab-VLAN100. L'accès Internet et SSH ont été testés. Les états peuvent changer après les dernières observations.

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

## 9. Vérifications restantes

- [ ] Redémarrer one-node après activation des services systemd et confirmer ens37 UP.
- [ ] Démarrer VM8 et confirmer le retour automatique de 10.100.100.1/24 sur le bridge VLAN.
- [ ] Identifier et corriger la suppression antérieure de virbr0.
- [ ] Clarifier l'écart entre l'adresse NAT déclarée par OpenNebula (192.168.122.12) et le bail DHCP observé dans Mint (192.168.122.120).
- [ ] Refaire un test Lab-ISOLATED documenté.
- [ ] Tester un trunk externe si le matériel et le réseau VMware le permettent.

*Document de travail : les résultats sont décrits selon les observations disponibles. Les éléments non testés de bout en bout restent signalés.*
