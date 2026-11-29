# Projet Cloud Privé avec OpenNebula 7.2

## 1. Présentation du projet

L'objectif de ce projet est de mettre en place une infrastructure de **cloud privé avec OpenNebula 7.2**, permettant de centraliser la gestion des ressources informatiques, de créer des machines virtuelles et de configurer différents réseaux virtuels depuis une interface Web.

L'infrastructure repose sur deux machines virtuelles Ubuntu Server hébergées sous VMware Workstation :

- **one-front** : serveur Front-end chargé de l'administration du cloud.
- **one-node** : nœud de virtualisation utilisant KVM et libvirt.

Plusieurs machines virtuelles Linux sont hébergées sur le nœud KVM afin de tester les fonctionnalités de virtualisation, de stockage et de réseau d'OpenNebula.

Le projet comprend également la mise en place de plusieurs réseaux virtuels, notamment un réseau NAT, un réseau isolé et un réseau VLAN 802.1Q.

---

## 2. Architecture du laboratoire

### 2.1. Infrastructure principale

| Machine | Rôle | Système | Adresse IP | RAM |
|---|---|---|---|---|
| one-front | Front-end OpenNebula | Ubuntu Server 24.04 | 192.168.137.135 | 2 Go |
| one-node | Hyperviseur KVM | Ubuntu Server 24.04 | 192.168.137.136 | 4 Go |

Ressources du PC physique :
- Processeur : Intel Core i5-3230M.
- Cœurs physiques : 2.
- Processeurs logiques : 4.
- Mémoire vive : environ 10 Go.

### 2.2. Réseaux VMware

L'infrastructure utilise deux réseaux VMware principaux :

| Réseau | Type | Sous-réseau | Utilisation |
|---|---|---|---|
| VMnet8 | NAT | 192.168.137.0/24 | Communication et administration |
| VMnet1 | Host-only | 192.168.100.0/24 | Réseau dédié aux tests VLAN |

Passerelle du réseau NAT VMware : `192.168.137.2`.

Sur `one-node`, les interfaces réseau sont :

| Interface | Utilisation | Adresse |
|---|---|---|
| ens33 | Administration / NAT | 192.168.137.136/24 |
| ens37 | Réseau dédié aux tests VLAN | Pas d'IPv4 configurée |

**Important :** l'interface `ens33` assure la communication avec le Front-end. L'interface `ens37` est réservée aux expérimentations VLAN.

---

## 3. Installation des composants

### 3.1. Sur le serveur Front-end (one-front)

Composants installés :

- `openssh-server` : permet les connexions SSH.
- `OpenNebula 7.2` : plateforme de gestion du cloud privé.
- `FireEdge` : interface Web d'administration.

OpenNebula est installé depuis son dépôt officiel.

Interface Web :

`http://192.168.137.135:2616`

Service OpenNebula : port `2633`.

### 3.2. Sur le nœud de virtualisation (one-node)

Composants installés :

- `qemu-kvm` : moteur de virtualisation.
- `libvirt-daemon-system` : service de gestion des machines virtuelles.
- `libvirt-clients` : outils d'administration libvirt.
- `bridge-utils` : gestion des ponts réseau.
- `virtinst` : outils de création de machines virtuelles.
- `qemu-system-x86` : émulation système x86.
- `qemu-utils` : gestion des disques virtuels.
- `opennebula-node-kvm` : intégration du nœud KVM avec OpenNebula.

---

## 4. Configuration de l'infrastructure OpenNebula

### 4.1. Configuration SSH

Une communication SSH entre le Front-end et le nœud de virtualisation a été configurée avec l'utilisateur `oneadmin`.

Communications vérifiées :
- one-front vers one-node.
- one-node vers one-front.

Le fichier `/etc/hosts` a également été complété pour permettre la résolution des noms des machines.

### 4.2. Ajout du nœud KVM

Depuis le Front-end, le nœud a été enregistré avec :

```bash
sudo -u oneadmin onehost create 192.168.137.136 -i kvm -v kvm
```

Vérification :

```bash
sudo -u oneadmin onehost list
```

Le nœud apparaît avec l'état `ON`.

### 4.3. Cluster

Le cluster par défaut `default` est utilisé.

Vérification :

```bash
sudo -u oneadmin onecluster show 0
```

Le nœud de virtualisation est associé au cluster.

### 4.4. Datastores

Trois datastores sont disponibles :

| ID | Nom | Type |
|---|---|---|
| 0 | system | SYSTEM |
| 1 | default | IMAGE |
| 2 | files | FILES |

Ils sont associés au cluster `default`.

---

## 5. Configuration des réseaux virtuels

Trois réseaux virtuels ont été configurés dans OpenNebula.

### 5.1. Réseau NAT — Lab-NAT

Ce réseau permet aux machines virtuelles d'accéder au réseau virtuel NAT.

| Paramètre | Valeur |
|---|---|
| ID | 0 |
| Nom | Lab-NAT |
| Type | IPv4 |
| VN_MAD | bridge |
| Bridge | virbr0 |
| Adresse réseau | 192.168.122.0 |
| Masque | 255.255.255.0 |
| Passerelle | 192.168.122.1 |
| DNS | 8.8.8.8 |
| Première adresse du pool | 192.168.122.10 |
| Taille du pool | 40 adresses |

Vérification :

```bash
sudo -u oneadmin onevnet show 0
```

### 5.2. Réseau isolé — Lab-ISOLATED

Un deuxième réseau virtuel a été créé pour tester la séparation des réseaux.

| Paramètre | Valeur |
|---|---|
| ID | 1 |
| Nom | Lab-ISOLATED |
| Type | IPv4 |
| VN_MAD | bridge |
| Bridge | virbr1 |
| Adresse réseau | 192.168.123.0/24 |
| Passerelle | 192.168.123.1 |

Vérification :

```bash
sudo -u oneadmin onevnet show 1
```

### 5.3. Réseau VLAN 100 — Lab-VLAN100

Un troisième réseau virtuel a été créé pour expérimenter la segmentation réseau avec le protocole IEEE 802.1Q.

| Paramètre | Valeur |
|---|---|
| ID | 2 |
| Nom | Lab-VLAN100 |
| VN_MAD | 802.1Q |
| Bridge prévu | onebr-vlan100 |
| Bridge type | linux |
| Interface physique | ens37 |
| VLAN ID | 100 |
| Adresse réseau | 10.100.100.0 |
| Masque | 255.255.255.0 |
| Première adresse du pool | 10.100.100.10 |
| Dernière adresse du pool | 10.100.100.50 |
| Taille du pool | 41 adresses |

Vérification :

```bash
sudo -u oneadmin onevnet show 2
```

Le réseau apparaît avec l'état `READY`.

Le pilote 802.1Q est installé sur `one-node` dans :

`/var/tmp/one/vnm/802.1Q/`

Le fichier `vlan_tag_driver.rb` contient notamment la méthode `create_vlan_dev`, qui utilise les commandes Linux pour créer une interface VLAN.

Exemple du mécanisme prévu :

```bash
ip link add link ens37 name ens37.100 type vlan id 100
ip link set ens37.100 up
```

La création du bridge et de l'interface VLAN est déclenchée lors de l'activation d'une machine virtuelle utilisant ce réseau.

**État actuel :** le réseau est créé et configuré dans OpenNebula. Le déploiement d'une VM sur ce réseau et le transport réel des trames VLAN restent à valider.

---

## 6. Création des images et machines virtuelles

### 6.1. Première expérimentation : Alpine Linux

Une première machine virtuelle Alpine Linux 3.24.2 a été installée afin de valider le fonctionnement de l'infrastructure.

Image utilisée :

`alpine-virt-3.24.2-x86_64.iso`

Configuration réalisée :
- Distribution : Alpine Linux 3.24.2.
- Nom : alpine-01.
- Interface réseau : eth0.
- Configuration IPv4 : DHCP.
- Disque système : vda.
- Mode d'installation : sys.
- Capacité du disque : environ 2 Go.

L'installation sur le disque virtuel et les tests réseau ont été effectués avec succès.

### 6.2. Machines virtuelles Lubuntu

Deux machines virtuelles sont actuellement enregistrées dans OpenNebula.

| ID | Nom | Système | CPU | RAM |
|---|---|---|---|---|
| 5 | lubuntu-01 | Lubuntu | 1 vCPU | 2 Go |
| 7 | lubuntu-02 | Lubuntu | 1 vCPU | 1 Go |

Configuration réseau :

**lubuntu-01 :**
- Réseau : Lab-NAT.
- Adresse IP : `192.168.122.10`.
- Bridge : `virbr0`.

**lubuntu-02 :**
- Réseau : Lab-NAT.
- Adresse IP : `192.168.122.11`.
- Réseau secondaire : Lab-ISOLATED.
- Adresse IP secondaire : `192.168.123.10`.
- Bridges : `virbr0` et `virbr1`.

Les deux machines ont été démarrées et leur configuration réseau a été vérifiée.

Elles ont ensuite été arrêtées temporairement afin de libérer les ressources pour les prochaines expérimentations.

---

## 7. Tests réseau et isolation

### 7.1. Tests du réseau NAT

Les tests réalisés avec Alpine Linux ont permis de vérifier :

| Test | Résultat |
|---|---|
| Détection de la carte réseau | Réussi |
| Activation de eth0 | Réussi |
| Attribution IP par DHCP | Réussi |
| Ping vers 192.168.122.1 | Réussi |
| Ping vers 8.8.8.8 | Réussi |
| Résolution DNS | Réussie |

### 7.2. Tests de VLAN avec Linux

Un laboratoire de test indépendant a également été préparé sur `one-node` avec un bridge Linux nommé `br-vlan-test`.

Des interfaces virtuelles et des espaces de noms réseau ont été utilisés pour tester :

- La communication entre deux interfaces appartenant au même VLAN.
- La séparation de deux réseaux VLAN différents.

Les communications au sein du même VLAN ont fonctionné, tandis que les communications entre VLAN distincts ont été bloquées dans le test d'isolation.

Ces tests valident le principe de segmentation VLAN au niveau du bridge Linux. Ils ne constituent pas encore une validation du transport VLAN entre les machines VMware.

---

## 8. Gestion des ressources

L'infrastructure est exécutée sur un ordinateur physique disposant d'environ 10 Go de RAM et d'un processeur à 2 cœurs physiques.

Configuration VMware conservée :

| Machine | RAM | CPU |
|---|---|---|
| one-front | 2 Go | Configuration actuelle |
| one-node | 4 Go | 2 vCPU |

La capacité du nœud KVM est limitée par les ressources physiques disponibles.

Avant l'arrêt temporaire des deux machines Lubuntu, OpenNebula affichait :

- CPU alloué : 200 / 200 (100 %).
- RAM allouée : 3 Go / 3,8 Go (79 %).

Pour éviter une surcharge du PC physique, les ressources VMware sont conservées sans augmentation.

---

## 9. État actuel du projet

### Travaux réalisés

- [x] Installation d'OpenNebula 7.2.
- [x] Installation et configuration de FireEdge.
- [x] Installation de KVM et libvirt.
- [x] Configuration SSH entre Front-end et nœud.
- [x] Ajout du nœud KVM dans OpenNebula.
- [x] Configuration du cluster `default`.
- [x] Configuration des datastores.
- [x] Création du réseau Lab-NAT.
- [x] Création du réseau Lab-ISOLATED.
- [x] Création du réseau Lab-VLAN100.
- [x] Configuration de l'interface dédiée `ens37`.
- [x] Vérification du pilote 802.1Q.
- [x] Installation d'une première VM Alpine Linux.
- [x] Création de deux VM Lubuntu.
- [x] Configuration de plusieurs interfaces réseau sur les VM.
- [x] Tests de connectivité NAT et DNS.
- [x] Tests d'isolation avec un bridge Linux et des espaces de noms réseau.
- [x] Vérification des scripts de préparation et de nettoyage du pilote VLAN.

### Travaux restant à réaliser

- [ ] Vérifier que les VM Lubuntu sont bien arrêtées et que les ressources ont été libérées.
- [ ] Préparer une troisième VM de test.
- [ ] Tester une distribution Linux Mint (ISO Cinnamon actuellement envisagée ; édition Xfce à privilégier pour économiser les ressources).
- [ ] Connecter une VM de test au réseau Lab-VLAN100.
- [ ] Vérifier la création de l'interface `ens37.100`.
- [ ] Vérifier la création du bridge `onebr-vlan100`.
- [ ] Tester l'attribution d'une adresse IP dans le réseau `10.100.100.0/24`.
- [ ] Vérifier le transport réel des trames VLAN dans l'environnement VMware.
- [ ] Tester la communication et l'isolation entre les réseaux virtuels.
- [ ] Effectuer les vérifications finales de fonctionnement de l'infrastructure.
- [ ] Réaliser les captures d'écran et rédiger le rapport final.

---

## 10. Conclusion provisoire

L'infrastructure de cloud privé basée sur OpenNebula 7.2 est installée et configurée.

Le Front-end communique avec le nœud de virtualisation KVM. Le cluster, les datastores et plusieurs réseaux virtuels sont opérationnels.

Deux machines virtuelles Lubuntu ont été créées et configurées avec plusieurs interfaces réseau. Une première expérimentation avec Alpine Linux a également permis de valider le fonctionnement du réseau NAT, l'attribution DHCP et la connectivité Internet.

La configuration du réseau VLAN 100 avec le pilote 802.1Q a été réalisée dans OpenNebula. Les mécanismes internes du pilote ont été examinés sur le nœud KVM.

La prochaine étape consiste à déployer une troisième machine virtuelle Linux Mint pour tester concrètement le réseau VLAN 100, puis à terminer les tests de segmentation et d'isolation réseau.

**Le projet est en cours de réalisation.**
