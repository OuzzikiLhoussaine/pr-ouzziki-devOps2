#!/usr/bin/env bash

set -Eeuo pipefail

NAMESPACE="${NAMESPACE:-shopflow}"

if ! command -v kubectl >/dev/null 2>&1; then
  echo "Erreur : kubectl est nécessaire." >&2
  exit 1
fi

read -r -p "Supprimer le namespace Kubernetes '${NAMESPACE}' et toutes ses ressources ? [y/N] " answer

if [[ "${answer}" != "y" && "${answer}" != "Y" ]]; then
  echo "Suppression annulée."
  exit 0
fi

kubectl delete namespace "${NAMESPACE}" --ignore-not-found
echo "Namespace '${NAMESPACE}' supprimé."
