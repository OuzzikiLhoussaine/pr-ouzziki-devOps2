# Pipeline Jenkins ShopFlow

Le fichier [`Jenkinsfile`](../Jenkinsfile) est un pipeline unique adapté au monorepo.

## Étapes

1. Tests parallèles Catalogue, Panier et Commandes ;
2. validation de la structure frontend ;
3. validation de `docker-compose.yml` ;
4. build parallèle des quatre images ;
5. publication conditionnelle vers Docker Hub ;
6. déploiement Kubernetes conditionnel.

## Credentials Jenkins

Créer un credential de type **Username with password** avec l’identifiant :

```text
dockerhub-credentials
```

Les paramètres `PUSH_IMAGES` et `DEPLOY_K8S` sont désactivés par défaut pour éviter toute publication ou modification accidentelle.

Pour publier sur Docker Hub, `IMAGE_NAMESPACE` doit contenir uniquement le nom d’utilisateur Docker Hub. Le pipeline ajoute ensuite les noms des images :

```text
IMAGE_NAMESPACE=ouzziki
ouzziki/catalogue:v<numéro-build>
ouzziki/panier:v<numéro-build>
ouzziki/commandes:v<numéro-build>
ouzziki/frontend:v<numéro-build>
```

La valeur ne doit contenir ni espace ni slash : ne pas écrire `ouzziki /catalogue` ou `ouzziki/shopflow`.

## Pipelines indépendants par microservice

Chaque microservice dispose de son **propre pipeline** avec son **propre cycle
de versions**, afin de permettre le déploiement d'un microservice sans
redéployer les autres :

| Job Jenkins | Jenkinsfile | Portée |
|---|---|---|
| `shopflow-catalogue` | `ci/jenkins/pipelines/catalogue/Jenkinsfile` | Catalogue uniquement |
| `shopflow-panier` | `ci/jenkins/pipelines/panier/Jenkinsfile` | Panier uniquement |
| `shopflow-commandes` | `ci/jenkins/pipelines/commandes/Jenkinsfile` | Commandes uniquement |

Chaque pipeline indépendant :

1. teste **son** microservice seul (`npm ci` + `npm test`) ;
2. construit **son** image Docker ;
3. publie **son** image vers Docker Hub (`PUSH_IMAGES`) ;
4. met à jour **son** Deployment Kubernetes via `kubectl set image` +
   `kubectl rollout status` (`DEPLOY_K8S`) — les autres pods ne sont jamais
   recréés ;
5. supporte un paramètre `SERVICE_VERSION` (ex : `v2`) pour publier une
   version explicite du microservice ; vide = `v{BUILD_NUMBER}`.

Créer les trois jobs dans Jenkins :

```bash
JENKINS_PASSWORD=xxxx ./scripts/create-jenkins-jobs.sh
```

(ou via l'interface : *New Item → Pipeline*, script path =
`ci/jenkins/pipelines/<service>/Jenkinsfile`).

Le pipeline monorepo [`Jenkinsfile`](../Jenkinsfile) reste disponible comme
vue globale : il construit et déploie l'ensemble de la plateforme en une
exécution (services + frontend).

## Prérequis de l’agent Jenkins

L’agent doit disposer de :

- Node.js et npm ;
- Docker avec permission d’exécution ;
- Docker Compose v2 ;
- kubectl si le déploiement Kubernetes est activé ;
- le plugin Jenkins Credentials Binding.

Une image Jenkins contenant les outils nécessaires est disponible dans [`ci/jenkins/`](jenkins/). Elle ajoute Node.js, npm, Docker, Docker Compose et kubectl à Jenkins.
