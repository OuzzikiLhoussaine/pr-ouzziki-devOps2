# Contrats d’API ShopFlow

Ce document sera complété avant l’implémentation des intégrations entre services.

## Conventions communes

- Toutes les requêtes et réponses utilisent JSON ;
- les identifiants sont validés côté serveur ;
- les erreurs utilisent le format `{ "error": "message" }` ;
- chaque service expose `GET /health` ;
- les URLs publiques passent par `/api/...` via l’Ingress.

## Services prévus

| Service | Préfixe public | Port interne |
|---|---|---:|
| Catalogue | `/api/catalogue` | 3000 |
| Panier | `/api/panier` | 3001 |
| Commandes | `/api/commandes` | 3002 |

Les formats détaillés des requêtes, réponses et erreurs seront ajoutés avant le développement du Panier et des Commandes.
