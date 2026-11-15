# ShopFlow — Plateforme e-commerce DevOps

Projet personnel DevOps II réalisé par **Ouzziki Lhoussaine**.

ShopFlow est une plateforme e-commerce composée de microservices indépendants, d’un frontend web, d’une base de données et d’une chaîne CI/CD. Ce dépôt utilise une organisation **monorepo** afin de faciliter le développement, les tests et le déploiement d’un projet réalisé individuellement.

## Objectifs

- Construire une API Catalogue fiable et documentée ;
- gérer les paniers et les commandes avec des contrats d’API clairs ;
- proposer une interface frontend responsive et professionnelle ;
- conteneuriser chaque composant avec Docker ;
- déployer les services avec Kubernetes ;
- automatiser le build, les tests et le déploiement avec Jenkins ;
- ajouter une supervision et des alertes ;
- appliquer un workflow Git propre et reproductible.

## Architecture du dépôt

```text
shopflow/
├── services/
│   ├── catalogue/       # Produits et stock
│   ├── panier/          # Gestion des paniers
│   └── commandes/       # Création et historique des commandes
├── frontend/            # Interface web statique ou React
├── database/            # Schémas et données initiales
├── infra/
│   ├── docker/          # Configurations Docker Compose
│   └── kubernetes/      # Deployments, Services et Ingress
├── monitoring/          # Configuration de supervision
├── ci/                  # Pipelines Jenkins et scripts CI
├── docs/                # Architecture, contrats et procédures
├── scripts/             # Scripts de développement et déploiement
└── .github/             # Modèles et automatisation GitHub
```

Le détail de l’architecture est disponible dans [`docs/architecture.md`](docs/architecture.md).

## État du projet

| Domaine | État |
|---|---|
| Initialisation du monorepo | ✅ Terminée |
| Architecture et documentation | ✅ Initialisées |
| API Catalogue | ⏳ À développer |
| API Panier | ⏳ À développer |
| API Commandes | ⏳ À développer |
| Frontend | ⏳ À développer |
| Tests automatisés | ⏳ À développer |
| Images Docker | ⏳ À développer |
| Kubernetes et Ingress | ⏳ À développer |
| CI/CD Jenkins | ⏳ À développer |
| Supervision et alertes | ⏳ À développer |

## Principes techniques

- **Node.js + Express** pour les microservices ;
- **PostgreSQL** pour les données persistantes ;
- **HTML/CSS/JavaScript moderne** ou React pour le frontend ;
- **Docker** pour les environnements reproductibles ;
- **Kubernetes** pour le déploiement ;
- **Jest + Supertest** pour les tests d’API ;
- variables d’environnement pour toute configuration externe ;
- aucune donnée sensible dans Git ;
- validation des entrées et gestion explicite des erreurs ;
- documentation maintenue avec le code.

## Démarrage prévu

Les services seront développés indépendamment et pourront être lancés séparément. Les commandes de démarrage seront ajoutées dans chaque README de service au fur et à mesure de l’implémentation.

## Workflow Git

```text
feature/* → dev → main
```

Chaque fonctionnalité doit être développée sur une branche dédiée, testée localement puis intégrée via Pull Request.

## Licence

Projet académique réalisé dans le cadre du module DevOps II.
