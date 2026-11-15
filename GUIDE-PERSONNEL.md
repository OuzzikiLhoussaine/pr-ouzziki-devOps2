# Guide personnel — Comprendre et présenter ShopFlow / ShopSmart (DevOps II)

> **Objectif** : te permettre de comprendre le projet du début à la fin, de le refaire, et de le présenter clairement (soutenance / démo) sans te perdre dans les détails.

---

## Sommaire

1. [Idée du projet en 2 minutes](#1-idée-du-projet-en-2-minutes)
2. [Architecture globale (vue d’ensemble)](#2-architecture-globale-vue-densemble)
3. [Les briques : à quoi sert chaque dossier](#3-les-briques--à-quoi-sert-chaque-dossier)
4. [Parcours fonctionnel (ce que fait l’utilisateur)](#4-parcours-fonctionnel-ce-que-fait-lutilisateur)
5. [Environnement local avec Docker Compose](#5-environnement-local-avec-docker-compose)
6. [Les tests (qualité)](#6-les-tests-qualité)
7. [CI/CD avec Jenkins (important)](#7-cicd-avec-jenkins-important)
8. [Kubernetes (Minikube + Ingress)](#8-kubernetes-minikube--ingress)
9. [Supervision avec Nagios (alertes)](#9-supervision-avec-nagios-alertes)
10. [Git, versions, branches (gouvernance)](#10-git-versions-branches-gouvernance)
11. [Sécurité (ce qui est fait / à savoir dire)](#11-sécurité-ce-qui-est-fait--à-savoir-dire)
12. [Scénarios de démo “parfaits” (à répéter)](#12-scénarios-de-démo-parfaits-à-répéter)
13. [Difficultés fréquentes + solutions rapides](#13-difficultés-fréquentes--solutions-rapides)
14. [Checklist avant soutenance](#14-checklist-avant-soutenance)
15. [FAQ express (réponses courtes)](#15-faq-express-réponses-courtes)

---

## 1. Idée du projet en 2 minutes

**ShopFlow / ShopSmart** est une mini plateforme e-commerce construite avec une **architecture microservices** :

- **Catalogue** : liste des produits, fiche produit, stock.
- **Panier** : ajoute/retire des articles pour un utilisateur (stocké en mémoire).
- **Commandes** : crée une commande à partir du panier, historique des commandes.
- **Frontend (ShopSmart)** : interface web (Nginx) qui appelle les API via un point d’entrée unique.

L’objectif DevOps est de montrer le cycle complet :
**développement → tests → images Docker → CI/CD Jenkins → déploiement Kubernetes → supervision Nagios**.

---

## 2. Architecture globale (vue d’ensemble)

### Flux principal (utile à expliquer à l’oral)

1. Le navigateur ouvre le **frontend**.
2. Le frontend appelle les API sous **`/api/*`**.
3. En **Docker Compose** : Nginx route vers les conteneurs services.
4. En **Kubernetes** : un **Ingress** route vers les Services ClusterIP.
5. **Catalogue** et **Commandes** utilisent **PostgreSQL** (base partagée, justifiée dans le rapport).
6. **Nagios** surveille la disponibilité HTTP (`/health`) des services.

### Schémas (dans le repo)

- `docs/images/logical-architecture.svg`
- `docs/images/monorepo-structure.svg`

> Conseil : ouvre-les dans le README ou le rapport pour les montrer.

---

## 3. Les briques : à quoi sert chaque dossier

| Dossier / fichier | Rôle |
|---|---|
| `services/catalogue/` | Microservice produits (Node.js/Express) |
| `services/panier/` | Microservice panier (mémoire) |
| `services/commandes/` | Microservice commandes + PostgreSQL |
| `frontend/` | Site statique + Nginx |
| `docker-compose.yml` | Stack locale complète |
| `k8s/` | Manifests Kubernetes (namespace, config, db, deploys, services, ingress) |
| `ci/jenkins/` | Jenkinsfile (global + pipelines indépendants par service) |
| `monitoring/nagios/` | Supervision Nagios (Compose + config) |
| `scripts/` | Scripts pratiques (déploiement, jobs Jenkins, demo) |
| `docs/` | Documentation, captures, rapports |

---

## 4. Parcours fonctionnel (ce que fait l’utilisateur)

### Parcours “happy path” à raconter

1. **Accueil / Catalogue** : recherche, tri, clic sur un produit.
2. **Fiche produit** : détails + ajout au panier.
3. **Panier** : modifier quantités, voir total, passer commande.
4. **Confirmation** : notification affichée.
5. **Historique** : commande visible avec statut et total.

### API (résumé)

- Catalogue : `GET /products`, `GET /products/:id`, `GET /health`
- Panier : `GET /:userId`, `POST /:userId/add`, `DELETE /:userId/remove/:productId`, `DELETE /:userId`
- Commandes : `POST /orders`, `GET /orders/:userId`, `GET /health`

---

## 5. Environnement local avec Docker Compose

### Démarrer la plateforme

```bash
docker compose up -d --build
docker compose ps
```

Tu dois voir les conteneurs en **healthy** (frontend, catalogue, panier, commandes, postgres, nagios selon ce que tu lances).

### Accès utiles

- Frontend : `http://localhost:8081` (si `FRONTEND_PORT=8081`)
- Nagios : `http://localhost:8082/nagios` (`nagiosadmin` / mot de passe dans env Compose)

### Pourquoi les healthchecks comptent

Chaque service expose `/health`. Compose + Kubernetes utilisent ces checks pour savoir si le service est prêt.

---

## 6. Les tests (qualité)

### Lancer les tests

```bash
cd services/catalogue && npm test
cd services/panier && npm test
cd services/commandes && npm test
```

### À dire à l’oral

- **29 tests** Jest/Supertest (catalogue/panier/commandes).
- Les tests sont exécutés dans les pipelines Jenkins.

---

## 7. CI/CD avec Jenkins (important)

### Deux types de pipelines

1. **Pipeline global** (`shopflow-pipeline`, Jenkinsfile monorepo)
   - teste les 3 services
   - build les 4 images
   - pousse sur Docker Hub (optionnel)
   - déploie sur Kubernetes (optionnel)

2. **Pipelines indépendants par microservice** (défi technique)
   - `shopflow-catalogue`, `shopflow-panier`, `shopflow-commandes`
   - test → build → push → déploiement **uniquement** de ce service (`kubectl set image` + `rollout status`)
   - paramètre `SERVICE_VERSION` (ex : `v2`)

### Démo clé (défi technique)

- Lancer `shopflow-catalogue` avec `SERVICE_VERSION=v2`.
- Vérifier : seul le pod/deployment catalogue change, panier/commandes/frontend restent intacts.

---

## 8. Kubernetes (Minikube + Ingress)

### Déploiement

```bash
./scripts/deploy-all.sh
kubectl -n shopflow get pods,svc,ingress
```

### Points importants à expliquer

- **Namespace** `shopflow`
- **ConfigMap** pour les URLs internes
- **Secret** pour les identifiants DB
- **Ingress** : routage unique `/` et `/api/*`
- **Probes** sur `/health`

### Mise à jour manuelle d’un service (exemple)

```bash
kubectl -n shopflow set image deployment/catalogue catalogue=ouzziki/catalogue:v2
kubectl -n shopflow rollout status deployment/catalogue
```

---

## 9. Supervision avec Nagios (alertes)

### Ce qu’on surveille

- Frontend + 3 microservices via `check_http` sur `/health`.

### Démo d’alerte (scénario à maîtriser)

1. Mettre le conteneur catalogue en panne (stop/pause selon la démo faite).
2. Observer **CRITICAL** dans Nagios + notification dans les logs.
3. Rétablir le service → retour **OK**.

> Dans le rapport, tu as les captures 23 et 24 (CRITICAL puis OK). Réutilise-les dans la présentation.

---

## 10. Git, versions, branches (gouvernance)

### Bonnes pratiques utilisées

- Branches : `feature/* → dev → main`
- `main` protégée (PR obligatoire, historique linéaire)
- Versioning sémantique : `v0.1.0` → `v1.1.0`
- Releases + `CHANGELOG.md`

### À dire

- Pas de commits “sales” sur `main` directement.
- Chaque release documente ce qui change.

---

## 11. Sécurité (ce qui est fait / à savoir dire)

- Pas de secrets dans le repo (Kubernetes Secret, credentials Jenkins).
- Images Alpine, multi-stage.
- `npm audit --omit=dev` sans vulnérabilité sur dépendances d’exécution (le reste est documenté).
- Healthchecks partout.

---

## 12. Scénarios de démo “parfaits” (à répéter)

### Démo A — Local (5 minutes)

1. `docker compose up -d --build && docker compose ps`
2. Ouvrir frontend → parcourir catalogue → panier → commande → historique.
3. Montrer `/health` d’un service (curl ou navigateur).

### Démo B — CI/CD (3 minutes)

1. Ouvrir Jenkins : montrer les 4 jobs.
2. Lancer `shopflow-catalogue` avec `SERVICE_VERSION=v2`.
3. Montrer build SUCCESS + image sur Docker Hub + pod mis à jour.

### Démo C — Kubernetes (3 minutes)

1. `kubectl -n shopflow get pods,svc,ingress`
2. Tester les routes `/api/catalogue/products` via Ingress.

### Démo D — Nagios (3 minutes)

1. Montrer dashboard OK.
2. Montrer captures CRITICAL → OK (et expliquer le mécanisme).

---

## 13. Difficultés fréquentes + solutions rapides

| Problème | Cause fréquente | Solution rapide |
|---|---|---|
| Frontend ne joint pas les API | Mauvaise URL ou port | Vérifier Nginx/Ingress et variables d’env |
| Pod en `CrashLoopBackOff` | DB non prête / secret manquant | Vérifier logs + ConfigMap/Secret + ordre de démarrage |
| Jenkins ne pousse pas sur Docker Hub | Credentials manquants | Vérifier credential `dockerhub-credentials` |
| Nagios pas à jour | Intervalle de checks | Attendre ou forcer un check (selon config) |

---

## 14. Checklist avant soutenance

- [ ] `docker compose ps` : tout healthy
- [ ] Frontend fonctionne (catalogue + panier + commande)
- [ ] Jenkins : au moins un build SUCCESS récent
- [ ] Kubernetes : pods Running, Ingress OK
- [ ] Nagios : dashboard OK + captures d’alerte prêtes
- [ ] README / rapport à jour (version affichée)

---

## 15. FAQ express (réponses courtes)

**Pourquoi une base PostgreSQL partagée ?**  
Données faiblement couplées (tables séparées par domaine), plus simple à opérer pour le projet, évolution vers une base par service possible.

**Pourquoi des pipelines indépendants ?**  
Pour déployer une nouvelle version d’un seul microservice sans redéployer les autres (exigence du sujet + démonstration).

**Pourquoi Nagios et pas seulement Kubernetes probes ?**  
Probes = santé interne du cluster ; Nagios = supervision/alerting orienté exploitation et démo d’alertes (selon contexte du TP).

---

## Fichiers à garder sous la main (raccourcis mentaux)

- `README.md` → vue d’ensemble + rapport “complet”
- `docs/rapport-academique.pdf` → version académique
- `docs/screenshots/` → preuves visuelles
- `ci/jenkins/pipelines/` → preuve du défi technique
- `monitoring/nagios/conf.d/` → preuve supervision

---

*Guide généré pour révision personnelle — adapte le ton à ta soutenance.*