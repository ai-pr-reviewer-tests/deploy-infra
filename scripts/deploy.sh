#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?Usage: deploy.sh <environment> <image-tag>}"
IMAGE_TAG="${2:?Usage: deploy.sh <environment> <image-tag>}"

echo "==> Deploying payments-api to ${ENVIRONMENT} with tag ${IMAGE_TAG}"

# Update kubeconfig
aws eks update-kubeconfig --name "payments-api-${ENVIRONMENT}" --region us-east-1

# Run helm upgrade
helm upgrade --install payments-api ./helm/payments-api \
  -f "helm/payments-api/values.yaml" \
  -f "helm/payments-api/values-${ENVIRONMENT}.yaml" \
  --set "image.tag=${IMAGE_TAG}" \
  --namespace payments --create-namespace \
  --wait --timeout 5m

echo "==> Deploy complete. Verifying rollout..."
kubectl rollout status deployment/payments-api -n payments --timeout=120s

echo "==> Done."
