# Rapport final — ShopFlow / ShopSmart

**Projet :** Plateforme e-commerce microservices avec chaîne DevOps complète
**Auteur :** Ouzziki Lhoussaine
**Cours :** DevOps II
**Dépôt :** https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2
**Version livrée :** `v0.2.4` (releases `v0.1.0` → `v0.2.4`)
**Date :** Novembre 2026

---

## Sommaire

1. [Introduction](#1-introduction)
2. [Architecture du projet](#2-architecture-du-projet)
3. [Stack technique](#3-stack-technique)
4. [Frontend ShopSmart](#4-frontend-shopsmart)
5. [Tests unitaires](#5-tests-unitaires)
6. [Docker Compose — environnement local](#6-docker-compose--environnement-local)
7. [CI/CD — Jenkins](#7-cicd--jenkins)
8. [Publication Docker Hub](#8-publication-docker-hub)
9. [Déploiement Kubernetes](#9-déploiement-kubernetes)
10. [Supervision — Nagios](#10-supervision--nagios)
11. [Gestion des versions](#11-gestion-des-versions)
12. [Gouvernance du dépôt](#12-gouvernance-du-dépôt)
13. [Sécurité](#13-sécurité)
14. [Difficultés rencontrées et solutions](#14-difficultés-rencontrées-et-solutions)
15. [Conclusion et perspectives](#15-conclusion-et-perspectives)

---

## 1. Introduction

Ce projet consiste à construire une plateforme e-commerce complète basée sur une
architecture **microservices**, puis à l'équiper d'une chaîne DevOps
professionnelle couvrant l'ensemble du cycle de vie applicatif :

- **développement** : trois services backend indépendants + un frontend web ;
- **tests** : suite de tests unitaires automatisés ;
- **conteneurisation** : images Docker multi-stage légères ;
- **orchestration** : déploiement Kubernetes avec Ingress ;
- **intégration / déploiement continus** : pipeline Jenkins ;
- **supervision** : contrôle de santé des services avec Nagios ;
- **gestion des versions** : versioning sémantique avec tags et GitHub Releases ;
- **gouvernance** : protection de la branche `main` et workflow par Pull Request.

La marque commerciale du site est **ShopSmart** ; le nom technique
(`shopflow`) est conservé pour les images Docker, le namespace Kubernetes et le
pipeline Jenkins.

---

## 2. Architecture du projet

Le projet est organisé en **monorepo** :

```text
pr-ouzziki-devOps2/
├── services/
│   ├── catalogue/    # API catalogue produits      (port 3000)
│   ├── panier/       # API panier                  (port 3001)
│   └── commandes/    # API commandes               (port 3002)
├── frontend/         # Site web statique (Nginx)   (port 80)
├── infra/
│   ├── docker/       # Fichiers liés à Docker
│   └── kubernetes/   # Manifests K8s + Ingress
├── monitoring/
│   └── nagios/       # Configuration de supervision
├── ci/
│   └── jenkins/      # Image Jenkins outillée
├── scripts/          # Scripts de déploiement / teardown
├── docs/             # Documentation, contrat d'API, captures
└── Jenkinsfile       # Pipeline monorepo
```

### Architecture logique

```text
                    ┌─────────────────────────────┐
   Navigateur ────▶ │   Nginx / Ingress (front)   │
                    └──────────────┬──────────────┘
                                   │ /api/*
              ┌────────────────────┼────────────────────┐
              ▼                    ▼                    ▼
       ┌─────────────┐      ┌─────────────┐      ┌─────────────┐
       │  catalogue  │      │    panier   │      │  commandes  │
       │   :3000     │      │    :3001    │      │    :3002    │
       └──────┬──────┘      └──────┬──────┘      └──────┬──────┘
              └────────────────────┼────────────────────┘
                                   ▼
                            ┌─────────────┐
                            │  PostgreSQL │
                            │   :5432     │
                            └─────────────┘
```

Chaque service expose un endpoint `/health` utilisé par la supervision et les
tests de conteneur.

---

## 3. Stack technique

| Domaine | Choix technique |
|---|---|
| Backend | Node.js + Express |
| Base de données | PostgreSQL 16 |
| Frontend | HTML / CSS / JavaScript (Nginx 1.27 Alpine) |
| Tests | Jest + Supertest |
| Conteneurs | Docker multi-stage, images Alpine |
| Orchestration | Kubernetes (Minikube), nginx Ingress |
| CI/CD | Jenkins (image personnalisée outillée) |
| Supervision | Nagios Core |
| Versioning | Git, versioning sémantique, GitHub Releases |
| Registre | Docker Hub (`ouzziki`) |

---

## 4. Frontend ShopSmart

Le frontend est un site statique servi par Nginx, qui consomme les trois APIs
via un routage `/api/*`. Il comprend trois pages : **Catalogue**, **Panier**
et **Commandes**.

### 4.1 Page Catalogue

La page d'accueil présente les six produits avec de vraies photographies, des
prix en **MAD**, le stock disponible et le logo de la marque.

![Catalogue ShopSmart](docs/screenshots/01-shopsmart-catalogue.png)

### 4.2 Fiche produit détaillée

Un clic sur une carte produit ouvre une fenêtre de détail : photo, description,
prix en MAD, stock et bouton d'ajout au panier. La fenêtre se ferme avec le
bouton `×`, la touche `Échap` ou un clic à l'extérieur.

![Détail produit](docs/screenshots/02-detail-produit.png)

### 4.3 Recherche et tri dynamiques

La page catalogue est dynamique : recherche instantanée par nom et description,
tri par nom, prix croissant/décroissant ou stock, compteur de résultats mis à
jour en temps réel — le tout sans rechargement de page.

![Recherche et tri](docs/screenshots/03-recherche-tri.png)

### 4.4 Panier

Le panier permet d'ajuster les quantités et affiche le total en MAD.

![Panier](docs/screenshots/04-panier.png)

### 4.5 Confirmation de commande

Après validation, un **toast** confirme la création de la commande
(`Commande #N créée avec succès.`), le panier est vidé automatiquement et la
commande apparaît dans l'historique.

![Historique des commandes](docs/screenshots/07-historique-commandes.png)

---

## 5. Tests unitaires

Chaque service possède sa propre suite de tests Jest + Supertest, soit
**29 tests unitaires** au total :

| Service | Tests | Couverture |
|---|---|---|
| Catalogue | 9 | ≈ 95 % |
| Panier | 11 (inclut le vidage du panier) | ≈ 90 % |
| Commandes | 9 | ≈ 87 % |

![Tests Catalogue](docs/screenshots/09a-tests-catalogue.png)

![Tests Panier](docs/screenshots/09b-tests-panier.png)

![Tests Commandes](docs/screenshots/09c-tests-commandes.png)

![Test services catalogue](docs/screenshots/09d-test-services-catalogue.png)

Lancement :

```bash
cd services/catalogue && npm test
cd services/panier    && npm test
cd services/commandes && npm test
```

---

## 6. Docker Compose — environnement local

`docker-compose.yml` démarre les cinq conteneurs (PostgreSQL, catalogue,
panier, commandes, frontend) avec des *healthchecks* ; tous affichent l'état
`healthy`.

![Docker Compose ps](docs/screenshots/08-docker-compose.png)

Port frontend configurable via la variable `FRONTEND_PORT` (défaut : 8080).

---

## 7. CI/CD — Jenkins

Le pipeline Jenkins est défini dans un **Jenkinsfile monorepo**. Jenkins
tourne dans un conteneur personnalisé (`shopflow/jenkins:tools`) incluant
Node.js, le CLI Docker, Docker Compose et kubectl, avec accès au socket Docker
et au kubeconfig Minikube.

Étapes du pipeline :

1. checkout du dépôt ;
2. installation des dépendances + **tests unitaires des 3 services** ;
3. build des images Docker (services + frontend) ;
4. publication sur Docker Hub (`PUSH_IMAGES=true`) ;
5. déploiement Kubernetes avec rollouts (`DEPLOY_K8S=true`).

Le build **#8** s'est terminé en `SUCCESS` : tests verts, images publiées
(tag `v8`) et cinq Deployments mis à jour sur Minikube.

![Jenkins build SUCCESS](docs/screenshots/11-jenkins-success.png)

Le pipeline valide la variable `IMAGE_NAMESPACE` avant la publication afin
d'éviter les pushes vers un mauvais namespace Docker Hub.

---

## 8. Publication Docker Hub

Les images sont publiées sous le namespace `ouzziki` :

- `ouzziki/catalogue`
- `ouzziki/panier`
- `ouzziki/commandes`
- `ouzziki/frontend`

![Images Docker Hub](docs/screenshots/12-dockerhub-images.png)

---

## 9. Déploiement Kubernetes

Le cluster **Minikube** héberge le namespace `shopflow` : 4 Deployments
(catalogue, panier, commandes, frontend) + un StatefulSet PostgreSQL, exposés
par des Services et routés par un **Ingress nginx** :

- `/` → frontend ;
- `/api/catalogue/*` → service catalogue ;
- `/api/panier/*` → service panier ;
- `/api/commandes/*` → service commandes.

### 9.1 Pods

![Pods Kubernetes](docs/screenshots/13-kubernetes-pods.png)

### 9.2 Deployments

![Deployments Kubernetes](docs/screenshots/14-kubernetes-deployments.png)

### 9.3 Services et Ingress

![Services et Ingress](docs/screenshots/15-kubernetes-ingress.png)

### 9.4 Validation des routes Ingress

Les routes ont été testées via un port-forward du contrôleur Ingress
(`kubectl -n ingress-nginx port-forward service/ingress-nginx-controller
18080:80`) : catalogue, panier et commandes répondent correctement.

![Tests des routes Ingress](docs/screenshots/16-tests-ingress.png)

Déploiement et suppression :

```bash
./scripts/deploy-all.sh    # déploiement complet
./scripts/teardown-all.sh  # suppression propre
```

---

## 10. Supervision — Nagios

Nagios Core surveille la disponibilité HTTP des quatre composants :

| Hôte surveillé | Service | Contrôle |
|---|---|---|
| shopflow-frontend | Frontend HTTP health | `check_http` port 80 |
| shopflow-catalogue | Catalogue HTTP health | `check_http /health :3000` |
| shopflow-panier | Panier HTTP health | `check_http /health :3001` |
| shopflow-commandes | Commandes HTTP health | `check_http /health :3002` |

Les quatre services sont en état **OK** (HTTP 200), avec les temps de réponse
affichés par Nagios.

![Dashboard Nagios](docs/screenshots/17-nagios-dashboard.png)

La configuration (hôtes, services, contacts, commandes de notification) vit
dans `monitoring/nagios/conf.d/` et est montée dans le conteneur Nagios,
relié au réseau Compose de la plateforme.

---

## 11. Gestion des versions

Le projet suit le **versioning sémantique**. Chaque version est taguée et
publiée comme GitHub Release avec ses notes :

| Version | Contenu principal |
|---|---|
| `v0.1.0` | MVP : 3 services, tests, Docker Compose, manifests K8s |
| `v0.2.0` | Contrat d'API documenté, seeds enrichis |
| `v0.2.1` | Correctifs pipeline (validation `IMAGE_NAMESPACE`) |
| `v0.2.2` | Intégration Nagios |
| `v0.2.3` | Vidage du panier après commande |
| `v0.2.4` | Identité visuelle ShopSmart, 6 produits, photos réalistes |

![GitHub Releases](docs/screenshots/18-github-releases.png)

---

## 12. Gouvernance du dépôt

La branche `main` est protégée sur GitHub :

- **Pull Request obligatoire** avant fusion ;
- **1 approbation requise** ;
- approbations obsolètes invalidées à chaque nouveau push ;
- **historique linéaire exigé** ;
- **force-push interdit** ;
- **suppression de branche interdite**.

Le workflow appliqué : branches `feature/*` → `dev` → Pull Request → `main`.

![Protection de la branche main](docs/screenshots/19-branch-protection.png)

---

## 13. Sécurité

- **Identifiants** : aucune donnée sensible dans le dépôt ; mots de passe via
  variables d'environnement (`NAGIOSADMIN_PASSWORD`, secrets PostgreSQL).
- **Dépendances runtime** : `npm audit --omit=dev` sans vulnérabilité ; les
  3 alertes faibles restantes sont limitées aux outils de développement
  (Jest) et documentées dans [`SECURITY.md`](SECURITY.md).
- **Images Docker** : bases Alpine, pas de root inutile, images légères.
- **Branche protégée** : voir section 12.
- **Crédits images** : sources photographiques listées dans
  [`frontend/ATTRIBUTIONS.md`](frontend/ATTRIBUTIONS.md).

---

## 14. Difficultés rencontrées et solutions

| Difficulté | Solution apportée |
|---|---|
| Push Jenkins refusé (exit 125) | Validation stricte de `IMAGE_NAMESPACE` dans le Jenkinsfile |
| Pipeline sans outils K8s/Docker | Image Jenkins personnalisée `shopflow/jenkins:tools` avec Node, Docker CLI, Compose, kubectl |
| Image Minikube périmée après rebuild | Tag unique par build + `minikube image load` + `kubectl set image` |
| Nagios ne chargeait pas les services ShopSmart | Ajout de `cfg_dir=/opt/nagios/etc/objects/shopflow` dans `nagios.cfg` puis validation `nagios -v` |
| Panier non vidé après commande | Nouvelle route `DELETE /api/panier/cart/:userId` + appel depuis le checkout + tests dédiés |
| Vulnérabilités npm dev-only | Non-correction forcée (risque de breaking change) ; documentation dans `SECURITY.md` |

---

## 15. Conclusion et perspectives

Le projet atteint son objectif : une plateforme e-commerce microservices
**fonctionnelle de bout en bout**, équipée d'une chaîne DevOps complète —
tests automatisés, conteneurisation, orchestration Kubernetes, pipeline
CI/CD, supervision, versioning et gouvernance Git.

**Perspectives d'évolution :**

- scan de vulnérabilités des images (Trivy) dans le pipeline ;
- déploiement continu automatique (webhook Jenkins) ;
- monitoring applicatif (Prometheus + Grafana) en complément de Nagios ;
- authentification utilisateur (JWT) et persistance du panier par utilisateur ;
- Helm chart pour simplifier les déploiements Kubernetes ;
- migration de la version 1.0 avec release `v1.0.0`.

---

*Document généré en novembre 2026 — captures d'écran disponibles dans
[`docs/screenshots/`](docs/screenshots/).*
