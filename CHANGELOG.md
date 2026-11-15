# Changelog

Toutes les modifications importantes du projet ShopFlow sont documentées dans ce fichier.

Le projet suit le versioning sémantique :

```text
MAJEURE.MINEURE.CORRECTIF
```

- **MAJEURE** : changement incompatible ;
- **MINEURE** : nouvelle fonctionnalité compatible ;
- **CORRECTIF** : correction compatible.

## [Non publié]

### À venir

- intégration Jenkins avec un registre Docker ;
- authentification utilisateur ;
- remplacement éventuel du stockage mémoire du Panier par Redis.

## [0.2.2] — 2026-11-15

### Ajouté

- intégration de Nagios avec Docker Compose ;
- surveillance HTTP des quatre composants ;
- configuration des contacts et notifications ;
- variables d’environnement pour le compte administrateur Nagios ;
- procédure de test d’un service indisponible et de son rétablissement.

## [0.2.1] — 2026-11-15

### Ajouté

- contrat d’API complet versionné `0.2.0` ;
- workflow Git documenté avec les branches `dev` et `feature/*` ;
- guide de contribution et checklist Pull Request ;
- intégration du contrat d’API dans `main` via Pull Request #1.

## [0.2.0] — 2026-11-15

### Ajouté

- démarrage et configuration du cluster Minikube avec le driver Docker ;
- activation de l’Ingress et du metrics-server ;
- validation des Deployments et Services Kubernetes ;
- validation des routes Ingress du Catalogue, du Panier, des Commandes et du Frontend ;
- procédure de test avec `kubectl port-forward` lorsque `minikube tunnel` n’est pas disponible ;
- documentation de sécurité des dépendances.

## [0.1.0] — 2026-11-15

### Ajouté

- structure monorepo ShopFlow ;
- API Catalogue avec PostgreSQL ;
- API Panier avec communication vers le Catalogue ;
- API Commandes avec transactions PostgreSQL ;
- frontend responsive Catalogue, Panier et Commandes ;
- tests Jest/Supertest des trois services ;
- images Docker multi-stage ;
- environnement Docker Compose complet ;
- manifests Kubernetes et Ingress ;
- scripts de déploiement et de suppression Kubernetes ;
- pipeline Jenkins monorepo ;
- configuration Nagios et checks HTTP ;
- documentation d’architecture et contrats d’API.

[Non publié]: https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2/compare/v0.2.2...HEAD
[0.2.2]: https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2/releases/tag/v0.2.2
[0.2.1]: https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2/releases/tag/v0.2.1
[0.2.0]: https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2/releases/tag/v0.2.0
[0.1.0]: https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2/releases/tag/v0.1.0
