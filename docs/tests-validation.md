# Plan de tests et preuves

## 1. État de validation connu

| Domaine | État connu | Action à faire pour le rendu |
|---|---|---|
| OpenNebula Front-end | Installé | Capture version et services |
| FireEdge | Configuré, port 2616 | Capture de connexion navigateur |
| Nœud KVM | Ajouté au cluster | Capture onehost list/show |
| SSH oneadmin | Configuré et testé | Refaire un test daté |
| Datastores | IDs 0, 1, 2 présents | Capture onedatastore list |
| Lab-NAT | Configuré, tests précédents réussis | Refaire DHCP, passerelle, DNS |
| Lab-ISOLATED | Configuré | Tester accès et isolation |
| VLAN 100 | VNET créé, READY observé | Déployer VM et tester le trafic |
| Linux Mint | VM ID 8 créée et démarrée | Terminer l'installation et tester |
| Sauvegarde | Procédure à documenter | Décrire et prouver un backup contrôlé |

## 2. T1 — État des services

Sur one-front :

~~~bash
sudo -u oneadmin onehost list
sudo -u oneadmin onecluster show 0
sudo -u oneadmin onedatastore list
sudo -u oneadmin onevnet list
~~~

Critères : hôte disponible, cluster et datastores visibles, VNET attendus présents.

## 3. T2 — Linux Mint ID 8

- [ ] Installation terminée sur le disque virtuel.
- [ ] La VM redémarre sans dépendre de l'ISO.
- [ ] Écran de connexion et bureau XFCE accessibles.
- [ ] Adresse IP obtenue sur Lab-NAT.
- [ ] Passerelle joignable.
- [ ] Résolution DNS fonctionnelle.

Preuves : onevm show 8, capture du bureau, ip -br address, ip route et résultats ping/DNS.

## 4. T3 — NAT

Depuis une VM :

~~~bash
ip -br address
ip route
ping -c 4 192.168.122.1
ping -c 4 8.8.8.8
getent hosts example.com
~~~

Un ping externe bloqué peut être lié au filtrage ICMP. Compléter par une vérification DNS ou HTTP si nécessaire.

## 5. T4 — Réseau isolé

Utiliser deux VM de test non critiques. Vérifier la communication attendue sur le segment isolé et l'absence de communication vers les réseaux non autorisés. Documenter routes et pare-feu.

## 6. T5 — VLAN 100

Suivre reseaux.md. Ne cocher le test que si une VM attachée à Lab-VLAN100 communique réellement sur le réseau attendu et si les preuves d'interface, d'adressage et de trafic sont conservées.

## 7. T6 — Ressources

Sur one-node :

~~~bash
free -h
df -h
virsh -c qemu:///system list --all
~~~

Sur one-front :

~~~bash
sudo -u oneadmin onehost show 0
sudo -u oneadmin onevm list
~~~

Conserver les mesures avec leur date. Ne pas présenter une ancienne mesure comme un état permanent.

## 8. Convention de nommage des preuves

Créer localement un dossier preuves/ :
- 01-fireedge.png
- 02-onehost-list.png
- 03-datastores.png
- 04-vnets.png
- 05-vm-linuxmint.png
- 06-linuxmint-desktop.png
- 07-nat-tests.png
- 08-vlan-interfaces.png
- 09-vlan-connectivity.png
- 10-resource-usage.png

Pour chaque preuve, noter date, machine et légende.

## 9. Règle de validation

- **Réalisé** : test exécuté avec résultat observé.
- **Configuré** : objet ou paramètre créé, sans preuve de fonctionnement complet.
- **À valider** : test non réalisé ou résultat incomplet.
- **Bloqué** : dépendance ou problème identifié.

Ne pas cocher un test sur la seule présence d'un objet dans l'interface OpenNebula.
