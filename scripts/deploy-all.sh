#!/usr/bin/env bash

set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
K8S_DIR="${ROOT_DIR}/infra/kubernetes"
NAMESPACE="${NAMESPACE:-shopflow}"
TIMEOUT="${K8S_TIMEOUT:-180s}"

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Erreur : la commande '$1' est nécessaire." >&2
    exit 1
  fi
}

require_command kubectl

echo "[1/8] Création du namespace"
kubectl apply -f "${K8S_DIR}/namespace.yaml"

echo "[2/8] Configuration et PostgreSQL"
kubectl apply -f "${K8S_DIR}/config.yaml"
kubectl apply -f "${K8S_DIR}/postgres.yaml"
kubectl rollout status deployment/postgres --namespace "${NAMESPACE}" --timeout "${TIMEOUT}"

echo "[3/8] Déploiement du Catalogue"
kubectl apply -f "${K8S_DIR}/catalogue.yaml"
kubectl rollout status deployment/catalogue --namespace "${NAMESPACE}" --timeout "${TIMEOUT}"

echo "[4/8] Déploiement du Panier"
kubectl apply -f "${K8S_DIR}/panier.yaml"
kubectl rollout status deployment/panier --namespace "${NAMESPACE}" --timeout "${TIMEOUT}"

echo "[5/8] Déploiement des Commandes"
kubectl apply -f "${K8S_DIR}/commandes.yaml"
kubectl rollout status deployment/commandes --namespace "${NAMESPACE}" --timeout "${TIMEOUT}"

echo "[6/8] Déploiement du Frontend"
kubectl apply -f "${K8S_DIR}/frontend.yaml"
kubectl rollout status deployment/frontend --namespace "${NAMESPACE}" --timeout "${TIMEOUT}"

echo "[7/8] Activation de l’Ingress"
kubectl apply -f "${K8S_DIR}/ingress.yaml"

echo "[8/8] État final"
kubectl get pods,services,ingress --namespace "${NAMESPACE}"

echo "Déploiement ShopFlow terminé."
