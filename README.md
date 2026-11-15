# ShopFlow — Plateforme e-commerce DevOps

Projet personnel DevOps II réalisé par **Ouzziki Lhoussaine**.

Version actuelle : **0.2.4** — ShopSmart et catalogue enrichi validés.

## Documentation

- 📄 **Rapport final du projet** : [`docs/final-report.md`](docs/final-report.md) — architecture, tests, pipeline Jenkins, Kubernetes, Nagios, versions et gouvernance, avec 18 captures d'écran.
- 🔌 Contrat d'API : [`docs/api-contract.md`](docs/api-contract.md)
- 🖼️ Sources des images : [`frontend/ATTRIBUTIONS.md`](frontend/ATTRIBUTIONS.md)
- 🔐 Notes de sécurité : [`SECURITY.md`](SECURITY.md)

## Sécurité des dépendances

Les dépendances runtime des trois services passent `npm audit --omit=dev` sans vulnérabilité. Les alertes faibles restantes concernent uniquement Jest et ses outils de développement ; elles sont documentées dans [`SECURITY.md`](SECURITY.md).

## Audit de la version 0.1.0

| Vérification | Résultat |
|---|---|
| Tests unitaires Catalogue | ✅ 9 tests réussis |
| Tests unitaires Panier | ✅ 10 tests réussis |
| Tests unitaires Commandes | ✅ 9 tests réussis |
| Docker Compose | ✅ 5 conteneurs `healthy` |
| Smoke tests via Nginx | ✅ Catalogue, Panier et Commandes accessibles |
| Validation syntaxique YAML | ✅ 8 manifests valides |
| Tag Git | ✅ `v0.1.0` publié |

Le pipeline Jenkins a été exécuté avec succès jusqu’au déploiement Kubernetes : build `#8`, tag d’image `v8`, publication Docker Hub et rollouts Kubernetes validés.

La mise à jour ShopSmart a également été déployée sur Minikube : frontend visible via l’Ingress et six produits disponibles dans le Catalogue.

Le déploiement Kubernetes sur Minikube est validé. La validation externe des routes Ingress nécessite encore l’exécution de `minikube tunnel` avec le driver Docker.

## Validation Minikube

Le cluster Minikube a été démarré avec :

```bash
minikube start --driver=docker
minikube addons enable ingress
minikube addons enable metrics-server
```

Le script `./scripts/deploy-all.sh` a été exécuté avec succès. Les cinq Pods sont `Running` et les Deployments Catalogue, Panier, Commandes et Frontend sont disponibles.

Avec le driver Docker, ouvrir un second terminal et lancer le tunnel pour exposer l’Ingress vers la machine hôte :

```bash
minikube tunnel
```

Puis récupérer l’adresse de l’Ingress :

```bash
kubectl get ingress shopflow -n shopflow
```

Tester les routes :

```bash
curl http://<INGRESS-IP>/api/catalogue/products
curl http://<INGRESS-IP>/api/panier/cart/user1
curl http://<INGRESS-IP>/api/commandes/orders/user1
curl http://<INGRESS-IP>/
```

Alternative sans privilèges root : rediriger temporairement le contrôleur Ingress vers le port local `18080` :

```bash
kubectl -n ingress-nginx port-forward service/ingress-nginx-controller 18080:80
```

Dans un deuxième terminal, tester :

```bash
curl http://127.0.0.1:18080/api/catalogue/products
curl http://127.0.0.1:18080/api/panier/cart/user1
curl http://127.0.0.1:18080/api/commandes/orders/user1
curl http://127.0.0.1:18080/
```

Ces routes Ingress ont été validées avec succès sur le cluster Minikube.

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

Les formats des requêtes, réponses et erreurs sont centralisés dans [`docs/api-contract.md`](docs/api-contract.md), version `0.2.0`.

## État du projet

| Domaine | État |
|---|---|
| Initialisation du monorepo | ✅ Terminée |
| Architecture et documentation | ✅ Initialisées |
| API Catalogue | ✅ Terminée |
| API Panier | ✅ Terminée |
| API Commandes | ✅ Terminée |
| Frontend | ✅ Terminé |
| Tests automatisés Catalogue, Panier et Commandes | ✅ Terminés |
| Images Docker Catalogue, Panier, Commandes et Frontend | ✅ Terminées |
| Environnement Docker Compose | ✅ Validé |
| Kubernetes et Ingress | ✅ Manifests créés |
| Scripts de déploiement Kubernetes | ✅ Terminés |
| Pipeline Jenkins monorepo | ✅ Créé |
| Monitoring Nagios | ✅ Configuration créée |
| CI/CD Jenkins | ⏳ À développer |
| Supervision et alertes | ⏳ À développer |

## Dernières étapes réalisées

### Service Catalogue

- API Express disponible sur le port `3000` ;
- routes `GET /health`, `GET /products` et `GET /products/:id` ;
- schéma PostgreSQL et données initiales ;
- 9 tests Jest/Supertest réussis ;
- couverture de code supérieure à 95 % ;
- image Docker multi-stage avec healthcheck ;
- conteneur testé avec succès sur `GET /health`.

### Commandes de vérification du Catalogue

```bash
cd services/catalogue
npm test
npm run test:coverage
docker build -t shopflow/catalogue:dev .
```

Les détails d’installation et de configuration se trouvent dans [`services/catalogue/README.md`](services/catalogue/README.md).

### Service Panier

- API de consultation, ajout et retrait des articles ;
- validation des identifiants, produits et quantités ;
- communication avec le Catalogue via `CATALOGUE_URL` ;
- stockage temporaire en mémoire ;
- tests unitaires avec Catalogue simulé ;
- image Docker multi-stage avec healthcheck ;
- contrat et commandes de lancement dans [`services/panier/README.md`](services/panier/README.md).

### Service Commandes

- création de commandes avec validation du payload ;
- statut initial `pending` ;
- historique des commandes par utilisateur ;
- schéma PostgreSQL avec relation entre `orders` et `order_items` ;
- création transactionnelle de la commande et de ses articles ;
- tests unitaires avec PostgreSQL simulé ;
- image Docker multi-stage avec healthcheck ;
- documentation dans [`services/commandes/README.md`](services/commandes/README.md).

### Frontend

- nom public du site : **ShopSmart** ;
- trois pages : Catalogue, Panier et Commandes ;
- interface responsive avec une identité visuelle ShopSmart ;
- six produits avec photos réalistes locales ;
- appels API relatifs préparés pour l’Ingress ;
- ajout au panier, suppression, total et création de commande ;
- vidage automatique du panier après création réussie d’une commande ;
- historique des commandes avec statuts ;
- image Nginx Alpine avec healthcheck ;
- documentation dans [`frontend/README.md`](frontend/README.md).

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

## Lancer toute la plateforme avec Docker Compose

Docker Compose démarre PostgreSQL, les trois microservices et le frontend dans un réseau privé commun :

PostgreSQL n’est volontairement pas exposé sur l’hôte. Les services y accèdent via le nom Docker `postgres:5432`.

```bash
docker compose up -d --build
```

Si le port `8080` est déjà utilisé, choisir un autre port :

```bash
FRONTEND_PORT=8081 docker compose up -d --build
```

Accès disponibles :

```text
Frontend : http://localhost:8080
Catalogue : http://localhost:8080/api/catalogue/products
Panier : http://localhost:8080/api/panier/cart/user1
Commandes : http://localhost:8080/api/commandes/orders/user1
```

Vérifier l’état des conteneurs :

```bash
docker compose ps
```

Arrêter l’environnement :

```bash
docker compose down
```

Pour supprimer également les données PostgreSQL locales :

```bash
docker compose down -v
```

L’environnement Compose a été validé avec les flux suivants : catalogue, ajout au panier, consultation du panier, création d’une commande et consultation de l’historique.

## Kubernetes

Les manifests Kubernetes sont disponibles dans [`infra/kubernetes/`](infra/kubernetes/). Ils contiennent PostgreSQL, les quatre services, les probes HTTP et l’Ingress.

Les images `shopflow/*:dev` doivent être disponibles dans le cluster. Avec Minikube, elles peuvent être construites directement dans l’environnement Docker de Minikube :

```bash
eval $(minikube docker-env)
docker compose build
kubectl apply -f infra/kubernetes/namespace.yaml
kubectl apply -f infra/kubernetes/config.yaml
kubectl apply -f infra/kubernetes/postgres.yaml
kubectl apply -f infra/kubernetes/catalogue.yaml
kubectl apply -f infra/kubernetes/panier.yaml
kubectl apply -f infra/kubernetes/commandes.yaml
kubectl apply -f infra/kubernetes/frontend.yaml
kubectl apply -f infra/kubernetes/ingress.yaml
kubectl get pods -n shopflow
```

Pour un cluster distant, remplacer les images `shopflow/*:dev` par les images publiées dans un registre Docker.

Les scripts automatisés sont disponibles dans [`scripts/`](scripts/) :

```bash
./scripts/deploy-all.sh
./scripts/teardown.sh
```

Le script de déploiement applique les ressources dans l’ordre suivant : namespace, configuration, PostgreSQL, Catalogue, Panier, Commandes, Frontend puis Ingress. Il attend également la disponibilité de chaque Deployment.

## CI/CD Jenkins

Le pipeline unique [`Jenkinsfile`](Jenkinsfile) teste les trois APIs, valide le frontend, construit les quatre images Docker et permet de publier ou déployer avec des paramètres Jenkins.

Lors d’une publication Docker Hub, le paramètre `IMAGE_NAMESPACE` doit être uniquement ton nom d’utilisateur Docker Hub, par exemple `ouzziki`, sans espace ni slash.

La configuration et les prérequis sont documentés dans [`ci/README.md`](ci/README.md).

Pour un agent Jenkins Docker complet, utiliser l’image documentée dans [`ci/jenkins/README.md`](ci/jenkins/README.md).

## Versioning et releases

Le projet suit le versioning sémantique :

```text
vMAJEURE.MINEURE.CORRECTIF
```

Exemples :

- `v1.0.0` : première version stable ;
- `v1.1.0` : nouvelle fonctionnalité compatible ;
- `v1.1.1` : correction de bug ;
- `v2.0.0` : changement incompatible.

Les modifications sont documentées dans [`CHANGELOG.md`](CHANGELOG.md). Pour créer une release :

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

## Monitoring

La configuration Nagios surveille les quatre composants avec leurs endpoints de santé. Les fichiers et la procédure de test sont documentés dans [`monitoring/README.md`](monitoring/README.md).

Nagios peut être lancé avec le fichier [`monitoring/nagios/docker-compose.yml`](monitoring/nagios/docker-compose.yml) sur le réseau Docker ShopFlow.

## Workflow Git

```text
feature/* → dev → main
```

Chaque fonctionnalité doit être développée sur une branche dédiée, testée localement puis intégrée via Pull Request.

Les règles détaillées sont disponibles dans [`CONTRIBUTING.md`](CONTRIBUTING.md). La branche `dev` est utilisée pour l’intégration avant publication sur `main`.

La branche `main` est protégée sur GitHub : Pull Request obligatoire, revue requise, historique linéaire, résolution des conversations et interdiction des force-push.

## Licence

Projet académique réalisé dans le cadre du module DevOps II.
