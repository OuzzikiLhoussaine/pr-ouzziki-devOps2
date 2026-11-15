# Supervision ShopFlow

ShopFlow utilise Nagios pour vérifier la disponibilité HTTP des quatre composants.

## Checks configurés

| Composant | Adresse Docker | Endpoint | Intervalle |
|---|---|---|---:|
| Frontend | `frontend:80` | `/` | 2 minutes |
| Catalogue | `catalogue:3000` | `/health` | 2 minutes |
| Panier | `panier:3001` | `/health` | 2 minutes |
| Commandes | `commandes:3002` | `/health` | 2 minutes |

Les configurations sont dans `monitoring/nagios/conf.d/` :

- `hosts.cfg` : hôtes surveillés ;
- `services.cfg` : vérifications HTTP ;
- `contacts.cfg` : contact et règles de notification ;
- `notification-commands.cfg` : commandes email.

## Démarrage avec Docker

Lancer Nagios sur le même réseau Docker que ShopFlow :

```bash
docker run -d --name shopflow-nagios \
  --network shopflow_shopflow \
  -p 8082:80 \
  -v "$(pwd)/monitoring/nagios/conf.d:/opt/nagios/etc/objects:ro" \
  jasonrivers/nagios:latest
```

L’interface est ensuite disponible sur :

```text
http://localhost:8082/nagios
```

Le chemin de montage peut dépendre de l’image Nagios utilisée. Vérifier la documentation de l’image et valider la configuration avant la mise en production.

## Procédure de test d’alerte

1. Vérifier que les quatre services sont `UP` dans Nagios ;
2. arrêter le conteneur Panier :

   ```bash
   docker compose stop panier
   ```

3. attendre les checks Nagios et vérifier l’état `CRITICAL` ;
4. vérifier la réception de la notification ;
5. redémarrer le service :

   ```bash
   docker compose start panier
   ```

6. attendre le retour à l’état `OK` et la notification de rétablissement.

L’adresse email `shopflow-alerts@example.com` doit être remplacée par une adresse réelle et un serveur SMTP doit être configuré avant d’utiliser les notifications.
