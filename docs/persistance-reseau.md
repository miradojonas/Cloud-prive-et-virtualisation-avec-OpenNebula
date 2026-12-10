# Accès Windows et persistance du routage VLAN 100

**Configuration enregistrée le 10 décembre 2026.** Les routes ont été enregistrées comme persistantes, mais leur restauration après le prochain redémarrage doit encore être vérifiée.

## 1. Architecture d'accès

| Équipement / interface | Adresse | Rôle |
|---|---|---|
| Windows — VMware Network Adapter VMnet1 | 192.168.100.2/24 | Hôte du réseau Host-only |
| one-node — ens37 | 192.168.100.10/24 | Lien Host-only vers Windows et interface parent VLAN |
| one-node — onebr-vlan100 | 10.100.100.1/24 | Passerelle du réseau VLAN 100 |
| Linux Mint VM8 — enp4s0 | 10.100.100.10/24 | Interface VLAN de la VM |

VMnet1 est un réseau VMware Host-only, sous-réseau `192.168.100.0/24`. L'interface de gestion `ens33` de one-node (192.168.137.136/24) et VMnet8 ne doivent pas être modifiées pendant cette configuration.

## 2. Configuration persistante sur one-node

### Interface ens37

Fichier `/etc/systemd/system/ens37-up.service` :

```ini
[Unit]
Description=Activation et configuration de ens37
After=network-pre.target
Before=network.target

[Service]
Type=oneshot
ExecStart=/usr/sbin/ip link set ens37 up
ExecStart=/usr/sbin/ip address replace 192.168.100.10/24 dev ens37
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
```

Le service est activé. Les commandes exécutées après modification :

```bash
sudo systemctl daemon-reload
sudo systemctl enable ens37-up.service
sudo systemctl restart ens37-up.service
sudo systemctl status ens37-up.service --no-pager
```

État observé le 10 décembre : `enabled`, `active (exited)`, les deux commandes `ExecStart` ont terminé avec `status=0/SUCCESS`.

### Transfert IPv4

Fichier `/etc/sysctl.d/99-opennebula-routing.conf` :

```ini
net.ipv4.ip_forward=1
```

Application :

```bash
sudo sysctl --system
sysctl net.ipv4.ip_forward
```

Résultat observé : `net.ipv4.ip_forward = 1`.

### Adresse du bridge VLAN

Le service `onebr-vlan100-address.service` est activé et actif. Il surveille l'apparition du bridge dynamique `onebr-vlan100` et applique `10.100.100.1/24` lorsqu'il existe. État observé le 10 décembre : `enabled`, `active (running)`.

## 3. Route persistante sur Linux Mint

La connexion NetworkManager `VLAN100` est attachée à `enp4s0`. La route de retour vers Windows a été enregistrée dans ce profil :

```bash
sudo nmcli connection modify "VLAN100" +ipv4.routes "192.168.100.0/24 10.100.100.1"
nmcli -f ipv4.routes connection show "VLAN100"
```

Valeur confirmée :

```text
ipv4.routes: { ip = 192.168.100.0/24, nh = 10.100.100.1 }
```

La route est stockée dans NetworkManager et sera réappliquée à l'activation du profil. Sa restauration après le prochain redémarrage doit encore être vérifiée.

## 4. Route persistante sur Windows

Dans PowerShell exécuté en administrateur :

```powershell
route -p add 10.100.100.0 mask 255.255.255.0 192.168.100.10
route print 10.100.100.0
```

La route persistante confirmée :

| Destination | Masque | Passerelle | Métrique |
|---|---|---|---:|
| 10.100.100.0 | 255.255.255.0 | 192.168.100.10 | 1 |

La commande `route print` a montré cette route dans les sections « Itinéraires actifs » et « Itinéraires persistants ».

## 5. Tests IP effectués depuis Windows

Le 10 décembre 2026, les tests suivants ont réussi :

| Commande | Destination | Résultat |
|---|---|---|
| `ping 192.168.100.10` | one-node / ens37 | 4/4, 0 % de perte |
| `ping 10.100.100.1` | Passerelle VLAN 100 | 4/4, 0 % de perte |
| `ping 10.100.100.10` | Linux Mint VM8 | 4/4, 0 % de perte |

Le ping vers Mint a fonctionné après ajout de la route de retour dans NetworkManager. Le chemin Windows → Mint est donc un **accès IP routé par one-node**.

## 6. Preuve des trames VLAN taguées

Sur one-node, la commande suivante a été exécutée pendant que Mint générait du trafic :

```bash
sudo tcpdump -eni ens37 'vlan 100'
```

La sortie a montré notamment :

- `ethertype 802.1Q (0x8100)` ;
- `vlan 100` ;
- trames Ethernet avec l'adresse source de l'interface VLAN de Mint.

Cela confirme la présence de trames taguées VLAN 100 sur `ens37`.

### Limite importante

Aucune capture n'a été effectuée sur l'adaptateur VMnet1 côté Windows (Wireshark n'était pas installé). Les pings réussis prouvent l'accès IP routé, et la capture sur `ens37` prouve la présence de tags VLAN côté one-node ; ces deux résultats ne prouvent pas que les trames 802.1Q sont transportées jusqu'à Windows. Le trunk complet jusqu'à l'adaptateur Windows reste **non démontré**.

## 7. Vérification à effectuer au prochain redémarrage

Après un arrêt complet planifié du laboratoire, contrôler sans modifier la configuration :

Sur one-node :

```bash
ip -4 addr show dev ens37
sysctl net.ipv4.ip_forward
sudo systemctl is-enabled ens37-up.service onebr-vlan100-address.service
sudo systemctl status ens37-up.service onebr-vlan100-address.service --no-pager
```

Sur Mint :

```bash
ip route
nmcli -f ipv4.routes connection show "VLAN100"
```

Sur Windows :

```powershell
route print 10.100.100.0
ping 192.168.100.10
ping 10.100.100.1
ping 10.100.100.10
```

Ne pas toucher à `ens33`, à VMnet8, à VM5 ou à VM7 pour réaliser ces vérifications.
