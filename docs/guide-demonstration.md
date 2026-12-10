# Guide de démonstration du P03

Ce guide propose un déroulé court fondé uniquement sur les fonctions effectivement testées dans le laboratoire. La démonstration et les captures doivent être réalisées par l'équipe sur les machines réelles.

## Préparation

- Démarrer one-front et one-node dans VMware.
- Vérifier que FireEdge est accessible à l'adresse http://192.168.137.135:2616.
- Vérifier que VM8 `linuxmint-01` est RUNNING.
- Laisser VM5 POWEROFF et VM7 UNDEPLOYED afin de préserver les ressources et leur état.
- Ne pas augmenter la RAM VMware ni créer une nouvelle VM.

## Déroulé proposé (4 à 6 minutes)

1. **Présenter l'infrastructure (30–45 s).** Montrer one-front, one-node, OpenNebula 7.2 et les ressources actuelles.
2. **Présenter FireEdge (45 s).** Montrer les hôtes, les datastores, les VNET et l'inventaire des VM.
3. **Présenter Linux Mint (45 s).** Montrer le bureau de VM8 et ses deux interfaces réseau.
4. **Démontrer le NAT (45 s).** Depuis Mint, afficher les résultats des tests vers `192.168.122.1`, `8.8.8.8` et `google.com`.
5. **Démontrer le VLAN local (60–90 s).** Montrer `10.100.100.10/24` dans Mint, `10.100.100.1/24` sur le bridge KVM et le ping 4/4.
6. **Montrer l'accès Windows (45–60 s).** Montrer VMnet1 (`192.168.100.2`), `ens37` (`192.168.100.10`) et les trois pings Windows vers one-node, la passerelle VLAN et Mint. Expliquer qu'il s'agit de routage IP.
7. **Montrer les trames taguées (30 s).** Montrer la capture `tcpdump` sur `ens37` contenant `802.1Q` et `vlan 100`.
8. **Montrer la persistance (30–45 s).** Afficher l'état des deux services systemd et les routes persistantes Windows/Mint. Préciser que la restauration après le prochain redémarrage reste à confirmer.
9. **Conclure avec les limites (30 s).** Expliquer que les tests prouvent l'accès IP routé depuis Windows et la présence des trames VLAN sur `ens37`, mais pas la réception du trunk tagué sur l'adaptateur VMnet1 Windows. Mentionner les points encore ouverts sur virbr0, l'adresse NAT et Lab-ISOLATED.

## Captures à préparer

- FireEdge : hôte, datastores, réseaux et VM.
- Mint : bureau, adresses IP et tests NAT/DNS.
- Nœud KVM : interfaces VLAN, bridge et services systemd.
- Windows : routes persistantes et tests ping vers one-node, la passerelle VLAN et Mint.
- `tcpdump` : trames taguées 802.1Q VLAN 100 observées sur `ens37`.
- Ping Mint vers `10.100.100.1`.
- Session SSH depuis Windows via one-node.
- Ressources CPU/RAM.

## Précautions de présentation

- Ne pas montrer de mot de passe, clé privée, jeton ou fichier secret.
- Ne pas affirmer que les trames VLAN 100 atteignent l'adaptateur VMnet1 de Windows : ce test n'a pas été effectué.
- Ne pas présenter Lab-ISOLATED comme validé tant qu'un test n'a pas été réalisé et enregistré.
- Ne pas inclure de capture simulée ou reconstruite comme preuve.
- Respecter le format, la durée et les critères demandés par l'enseignant.
