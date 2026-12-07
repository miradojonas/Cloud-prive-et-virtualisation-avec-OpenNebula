# Guide d'installation et de déploiement

Ce document décrit l'ordre de mise en place du laboratoire P03. Il sert de procédure reproductible ; il ne faut pas exécuter toutes les commandes à l'aveugle sur une infrastructure déjà configurée.

## 1. Préparer VMware

Deux machines Ubuntu Server 24.04 sont utilisées :

| VM | Rôle | Ressources actuelles |
|---|---|---|
| one-front | Front-end OpenNebula | 2 Go RAM |
| one-node | Hyperviseur KVM | 4 Go RAM, 2 vCPU |

Réseaux VMware :
- VMnet8 NAT : 192.168.137.0/24, passerelle 192.168.137.2.
- VMnet1 Host-only : réseau secondaire pour les expérimentations VLAN.

Conserver les allocations actuelles. Le PC physique étant limité en mémoire, ne pas augmenter les ressources VMware pour les tests prévus.

## 2. Vérifier l'adressage

Adresses documentées :
- one-front : 192.168.137.135/24.
- one-node : 192.168.137.136/24.

Avant toute modification réseau, relever l'état réel :

~~~bash
ip -br address
ip route
sudo netplan get
~~~

Les entrées /etc/hosts doivent correspondre aux adresses réellement utilisées :

~~~text
192.168.137.135 one-front.lab one-front
192.168.137.136 one-node.lab one-node
~~~

Sur one-node, ens33 est l'interface de gestion. Ne pas la modifier pendant les expérimentations VLAN.

## 3. Installer le Front-end

Le laboratoire utilise OpenNebula 7.2 et FireEdge sous Ubuntu Server 24.04. Utiliser le dépôt officiel OpenNebula correspondant à Ubuntu Noble et suivre la documentation de la version 7.2 : https://docs.opennebula.io/7.2/

Composants présents : OpenNebula (oned), FireEdge et OpenSSH Server.

- FireEdge : http://192.168.137.135:2616
- Service OpenNebula : TCP 2633

Contrôles :

~~~bash
systemctl list-units '*one*'
sudo -u oneadmin oneuser show 0
~~~

Identifier le nom réel des unités systemd avant de consulter leurs journaux.

## 4. Installer le nœud KVM

Composants présents sur one-node :
- qemu-kvm
- libvirt-daemon-system
- libvirt-clients
- bridge-utils
- virtinst
- qemu-system-x86
- qemu-utils
- opennebula-node-kvm

Contrôles :

~~~bash
sudo systemctl status libvirtd
virsh -c qemu:///system list --all
lsmod | grep kvm
~~~

Documentation officielle : https://docs.opennebula.io/7.2/installation_and_configuration/hosts_and_clusters/hosts/kvm/

## 5. Configurer et tester SSH

La communication SSH entre oneadmin sur le Front-end et le nœud est nécessaire aux opérations OpenNebula.

Depuis one-front :

~~~bash
getent hosts one-node.lab
sudo -u oneadmin ssh oneadmin@one-node.lab hostname
~~~

Tester le retour depuis one-node si la configuration le prévoit :

~~~bash
getent hosts one-front.lab
sudo -u oneadmin ssh oneadmin@one-front.lab hostname
~~~

Ne jamais publier de clé privée, de mot de passe ni de fichier d'authentification dans Git.

## 6. Enregistrer l'hôte et vérifier le cluster

Uniquement si l'hôte n'existe pas déjà :

~~~bash
sudo -u oneadmin onehost create 192.168.137.136 -i kvm -v kvm
sudo -u oneadmin onehost list
sudo -u oneadmin onecluster show 0
~~~

Ne pas recréer un hôte ou un cluster existant. Vérifier les IDs et l'état avant toute création.

## 7. Vérifier les datastores

Datastores documentés :

| ID | Nom | Type |
|---|---|---|
| 0 | system | SYSTEM |
| 1 | default | IMAGE |
| 2 | files | FILES |

~~~bash
sudo -u oneadmin onedatastore list
sudo -u oneadmin onedatastore show 0
sudo -u oneadmin onedatastore show 1
sudo -u oneadmin onedatastore show 2
~~~

Ne jamais supprimer ni reformater un datastore pour résoudre un problème de capacité sans diagnostic et sauvegarde.

## 8. Vérifier les réseaux, images et VM

Les trois VNET sont décrits dans reseaux.md. Les fichiers sous templates/ sont des exemples : ne pas les importer tels quels sans vérifier les IDs et les paramètres.

~~~bash
sudo -u oneadmin onevnet list
sudo -u oneadmin oneimage list
sudo -u oneadmin onetemplate list
sudo -u oneadmin onevm list
~~~

Les IDs OpenNebula sont propres à chaque installation.

## 9. Documentation officielle

- OpenNebula 7.2 : https://docs.opennebula.io/7.2/
- Installation : https://docs.opennebula.io/7.2/software/installation/
- Hôtes KVM : https://docs.opennebula.io/7.2/installation_and_configuration/hosts_and_clusters/hosts/kvm/
- Gestion réseau : https://docs.opennebula.io/7.2/management_and_operations/network_management/

**Précaution :** ce document est une procédure, pas un script à exécuter intégralement. Toute création, suppression, redémarrage ou modification réseau doit être précédée d'un contrôle de l'état réel.
