# Sécurité du dépôt

Ce dépôt documente un laboratoire pédagogique OpenNebula. Il ne doit contenir aucun secret ni aucune donnée permettant d'accéder aux machines.

## Ne jamais publier

- mots de passe, jetons, cookies ou fichiers `.env` ;
- clés privées SSH, certificats privés ou fichiers d'authentification ;
- exports de configuration contenant des secrets ;
- images ISO, disques virtuels, snapshots ou sauvegardes ;
- captures d'écran montrant des mots de passe, clés, sessions privées ou données personnelles non nécessaires.

## Avant chaque commit

1. Examiner `git status` et la liste des fichiers ajoutés.
2. Vérifier le contenu des fichiers de configuration et des captures.
3. Confirmer qu'aucun disque, ISO, secret ou sauvegarde n'est inclus.
4. Préférer les modèles anonymisés avec extension `.example`.

Le fichier `.gitignore` exclut plusieurs formats sensibles et volumineux, mais il ne remplace pas une vérification manuelle.
