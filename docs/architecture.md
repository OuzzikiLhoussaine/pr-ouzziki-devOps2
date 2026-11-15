# Architecture ShopFlow

## Vue générale

```text
                         Utilisateur
                              │
                              ▼
                    ┌───────────────────┐
                    │ Frontend Web      │
                    │ Nginx :80         │
                    └─────────┬─────────┘
                              │ /api/*
                              ▼
                    ┌───────────────────┐
                    │ Kubernetes Ingress│
                    └──────┬────┬───────┘
                           │    │
                 ┌─────────┘    └─────────┐
                 ▼                        ▼
        ┌─────────────────┐      ┌─────────────────┐
        │ Catalogue :3000 │      │ Panier :3001    │
        └────────┬────────┘      └────────┬────────┘
                 │                        │
                 │                        │
                 │              ┌─────────▼────────┐
                 │              │ Commandes :3002  │
                 │              └─────────┬────────┘
                 │                        │
                 └────────────┬───────────┘
                              ▼
                    ┌───────────────────┐
                    │ PostgreSQL        │
                    │ données persist.  │
                    └───────────────────┘
```

## Services

| Service | Port | Responsabilité | Stockage |
|---|---:|---|---|
| Frontend | 80 | Interface catalogue, panier et commandes | Navigateur |
| Catalogue | 3000 | Produits, prix et stock | PostgreSQL |
| Panier | 3001 | Ajout, retrait et consultation du panier | Mémoire ou Redis |
| Commandes | 3002 | Création et historique des commandes | PostgreSQL |

## Flux principaux

### Consultation du catalogue

```text
Navigateur → Ingress → Frontend → /api/catalogue → Catalogue → PostgreSQL
```

### Ajout au panier

```text
Navigateur → Ingress → Panier
                         │
                         └── vérification du produit → Catalogue
```

### Création d’une commande

```text
Navigateur → Panier → Commandes → PostgreSQL
```

## Règles d’intégration

- Les URLs publiques passent par l’Ingress ;
- les URLs internes sont configurées par variables d’environnement ;
- les services ne contiennent pas d’URLs d’environnement codées en dur ;
- les contrats JSON sont documentés dans `docs/api-contract.md` ;
- chaque service expose `GET /health` pour les probes Kubernetes et la supervision.
