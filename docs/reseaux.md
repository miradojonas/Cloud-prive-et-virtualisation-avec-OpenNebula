# Réseaux virtuels et validation VLAN

## 1. Vue d'ensemble

| ID | Réseau OpenNebula | Pilote | Bridge | Sous-réseau |
|---|---|---|---|---|
| 0 | Lab-NAT | bridge | virbr0 | 192.168.122.0/24 |
| 1 | Lab-ISOLATED | bridge | virbr1 | 192.168.123.0/24 |
| 2 | Lab-VLAN100 | 802.1Q | onebr-vlan100 (prévu) | 10.100.100.0/24 |

## 2. Lab-NAT — VNET 0

- Bridge : virbr0
- Réseau : 192.168.122.0/24
- Passerelle : 192.168.122.1
- DNS déclaré : 8.8.8.8
- Pool : 192.168.122.10 à 192.168.122.49

Les tests précédents avec Alpine ont validé DHCP, ping de la passerelle, connectivité IP externe et résolution DNS. Refaire ces tests et conserver des preuves datées pour le rendu.

## 3. Lab-ISOLATED — VNET 1

- Bridge : virbr1
- Réseau : 192.168.123.0/24
- Passerelle déclarée : 192.168.123.1
- Pool : 192.168.123.10 à 192.168.123.50

La VM lubuntu-02 a précédemment utilisé 192.168.123.10. Une connexion SSH depuis le poste de travail a été testée lors des essais antérieurs.

## 4. Lab-VLAN100 — VNET 2

Configuration OpenNebula enregistrée :
- VN_MAD : 802.1Q
- BRIDGE : onebr-vlan100
- BRIDGE_TYPE : linux
- PHYDEV : ens37
- VLAN_ID : 100
- Réseau : 10.100.100.0/24
- Pool : 10.100.100.10 à 10.100.100.50

Sur one-node, ens37 est la seconde carte associée à VMnet1 Host-only. ens33 est l'interface de gestion et ne doit pas être modifiée.

Le pilote OpenNebula se trouve dans /var/tmp/one/vnm/802.1Q/. Une sous-interface VLAN a pu être créée manuellement lors d'un essai local. Cela ne prouve pas que les trames VLAN traversent VMware ou atteignent une autre machine.

## 5. Plan de validation VLAN

### A. Contrôles sans modification

Sur one-node :

~~~bash
ip -br link
ip -d link show ens37
ip -d link show type vlan
bridge link
lsmod | grep 8021q
~~~

Sur one-front :

~~~bash
sudo -u oneadmin onevnet show 2
sudo -u oneadmin onevm list
~~~

### B. Préparer une VM de test

Ne pas utiliser VM5 ou VM7 sans autorisation. Préparer une VM indépendante et légère, vérifier les ressources disponibles, puis l'attacher au VNET ID 2.

Avant l'instanciation, confirmer que la VM est indépendante, que CPU et mémoire sont disponibles, que le VNET sélectionné est Lab-VLAN100 et que ens33 ne sera pas modifiée.

### C. Observer le déploiement

Après activation de la VM de test, sur one-node :

~~~bash
ip -d link show
bridge link
~~~

Sur one-front :

~~~bash
sudo -u oneadmin onevnet show 2
sudo -u oneadmin onevm show <ID_VM_TEST>
~~~

Remplacer <ID_VM_TEST> par l'ID réel. Ne pas supposer que les bridges et sous-interfaces ont été créés avant de les observer.

### D. Tester l'adressage et la connectivité

Dans la VM :

~~~bash
ip -br address
ip route
ping -c 4 <IP_DE_L_AUTRE_VM>
~~~

Comparer la connectivité entre deux VM sur le même VLAN et vers une VM d'un autre réseau. Tenir compte des routes, passerelles et pare-feu : un ping bloqué ne prouve pas à lui seul l'isolation VLAN.

## 6. Interprétation des résultats

| Observation | Ce que cela prouve |
|---|---|
| VNET 2 en READY | Objet réseau accepté par OpenNebula |
| Sous-interface VLAN visible | Configuration locale 802.1Q créée |
| VM obtient une IP du réseau attendu | Adressage de la VM fonctionnel |
| Deux VM du VLAN communiquent | Connectivité testée sur ce segment |
| Deux segments distincts ne communiquent pas | Isolation observée dans les conditions du test |
| Capture montrant les tags sur le lien concerné | Preuve supplémentaire du transport 802.1Q |

Un test de bridge Linux local ne doit pas être présenté comme preuve de transport VLAN physique ou entre hôtes.

## 7. Captures à conserver

- VNET 2 dans OpenNebula.
- Interfaces réseau de one-node.
- Interfaces VLAN et bridges effectivement créés.
- Configuration IP de la VM de test.
- Résultats des pings et tests d'isolation.
- Si possible, capture tcpdump sur l'interface pertinente pour observer les trames 802.1Q.
