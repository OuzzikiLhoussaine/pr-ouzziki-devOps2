# Déploiement cloud — UpCloud Kubernetes (UKS)

Amélioration par rapport au déploiement Minikube local : la même application
ShopSmart déployée sur un cluster Kubernetes managé UpCloud (zone ES-MAD1),
accessible publiquement via un LoadBalancer UpCloud.

## Différences avec Minikube

- Images publiques Docker Hub `ouzziki/*:cloud` (le nœud cloud ne voit pas
  les images locales `shopflow/*:dev`).
- Secret `shopflow-secrets` créé manuellement dans le cluster, jamais dans Git.
- `PGDATA=/var/lib/postgresql/data/pgdata` : le volume CSI contient un dossier
  `lost+found`, PostgreSQL refuse le point de montage comme répertoire de données.
- Ingress nginx installé par Helm avec un LoadBalancer UpCloud en mode TCP
  (annotation `service.beta.kubernetes.io/upcloud-load-balancer-config`,
  backends nommés `http`/`https` comme les ports du service).

## Déployer

```bash
export KUBECONFIG=~/shopflow-upcloud_kubeconfig.yaml
kubectl apply -f infra/kubernetes-cloud/namespace.yaml
kubectl -n shopflow create secret generic shopflow-secrets \
  --from-literal=POSTGRES_DB=shopflow \
  --from-literal=POSTGRES_USER=shopflow \
  --from-literal=POSTGRES_PASSWORD='<mot-de-passe>' \
  --from-literal=DATABASE_URL='postgres://shopflow:<mot-de-passe>@postgres:5432/shopflow'
kubectl apply -f infra/kubernetes-cloud/
kubectl -n shopflow get pods
```

## Jenkins

Les pipelines indépendants acceptent `DEPLOY_TARGET=upcloud` ; le kubeconfig
est fourni par le credential Jenkins secret-file `kubeconfig-upcloud`.

> Supprimer le cluster, le LoadBalancer et les volumes après la soutenance
> pour arrêter la facturation.
