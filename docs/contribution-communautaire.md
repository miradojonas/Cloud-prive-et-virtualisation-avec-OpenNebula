# Contribution à la communauté OpenNebula

Dans le cadre du projet P03, une contribution documentaire a été proposée au projet OpenNebula. Elle porte sur les précautions à prendre lorsque le nœud KVM hébergeant OpenNebula fonctionne lui-même dans une machine virtuelle (par exemple sous VMware), notamment pour le transport des trames VLAN 802.1Q.

## Pull Request soumise

- **Projet destinataire :** [OpenNebula/one-docs](https://github.com/OpenNebula/one-docs)
- **Pull Request :** [#1223 — Document VLAN checks for virtualized KVM nodes](https://github.com/OpenNebula/one-docs/pull/1223)
- **Branche proposée :** `docs/clarify-vlan-virtualized-host`
- **Fichier documentaire concerné :** `content/product/cluster_configuration/networking_system/vlan.md`
- **État au 11 décembre 2026 :** ouverte, en attente de revue par les mainteneurs.

## Contenu de la contribution

La proposition ajoute des explications pratiques sur les points suivants :

- le commutateur virtuel et le port group de l'hyperviseur externe doivent autoriser le passage du trafic VLAN nécessaire ;
- l'interface indiquée dans `PHYDEV` doit être celle reliée à l'uplink VLAN ;
- les commandes `ip` et `tcpdump` permettent de contrôler les interfaces et l'arrivée des trames taguées ;
- observer des trames VLAN sur l'interface ne suffit pas à démontrer la connectivité de bout en bout : des tests entre la VM, la passerelle et un autre hôte du VLAN restent nécessaires.

Cette amélioration est liée aux expérimentations du laboratoire P03 avec un nœud KVM virtualisé sous VMware et un réseau OpenNebula VLAN 100.

## Preuve et suivi

Le lien public de la Pull Request constitue la preuve de soumission de la contribution communautaire. La proposition n'est pas encore considérée comme acceptée ou intégrée : son état devra être actualisé après la revue des mainteneurs.

Pour le dossier P03, conserver également les éventuels commentaires de revue et, si la PR est fusionnée, ajouter la date et le lien du commit de fusion.

