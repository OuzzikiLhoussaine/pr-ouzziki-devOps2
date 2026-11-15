# Agent Jenkins ShopFlow

L’image [`Dockerfile`](Dockerfile) étend Jenkins LTS avec les outils utilisés par le pipeline :

- Node.js et npm ;
- Docker CLI ;
- Docker Compose v2 ;
- kubectl ;
- Git.

Le conteneur doit recevoir le socket Docker de l’hôte et le groupe du socket :

```bash
docker build -t shopflow/jenkins:tools ci/jenkins
docker run -d \
  --name shopflow-jenkins \
  -p 8088:8080 \
  -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --group-add "$(stat -c '%g' /var/run/docker.sock)" \
  shopflow/jenkins:tools
```

Le volume `jenkins_home` conserve les utilisateurs, credentials, jobs et plugins existants.
