#!/usr/bin/env bash
# deploy/mock-data/load_dumps_k8s.sh
# Loads the mock data dumps into the Kubernetes PostgreSQL StatefulSet (`postgres-0`),
# REPLACING all six databases' current data.
# WARNING: Mock data accounts share the demo password `SwiftDrop@2026`.
# Run from the repository root on the k3s host:
#   bash deploy/mock-data/load_dumps_k8s.sh
set -euo pipefail

NAMESPACE=${NAMESPACE:-swiftdrop}
DUMPS=deploy/mock-data/dumps
DATABASES="auth_db:auth pricing_db:pricing parcel_db:parcel dispatch_db:dispatch merchant_db:merchant notification_db:notif"
SERVICES="auth-service pricing-service parcel-service dispatch-service merchant-service notification-service"

if [ -z "${KUBECONFIG:-}" ]; then
  if [ -r "$HOME/.kube/config" ]; then
    export KUBECONFIG="$HOME/.kube/config"
  else
    export KUBECONFIG="/etc/rancher/k3s/k3s.yaml"
  fi
fi

echo "==> Scaling down backend deployments in namespace '$NAMESPACE'..."
kubectl scale deployment -n "$NAMESPACE" $SERVICES --replicas=0
for s in $SERVICES; do
  kubectl wait -n "$NAMESPACE" --for=delete pod -l "app.kubernetes.io/name=$s" --timeout=120s 2>/dev/null || true
done

echo "==> Importing SQL dumps into postgres-0..."
for pair in $DATABASES; do
  db=${pair%%:*}; owner=${pair##*:}
  kubectl exec -n "$NAMESPACE" postgres-0 -- psql -U postgres -q -v ON_ERROR_STOP=1 \
    -c "DROP DATABASE IF EXISTS $db WITH (FORCE)" -c "CREATE DATABASE $db OWNER $owner"
  kubectl exec -i -n "$NAMESPACE" postgres-0 -- psql -U postgres -d "$db" -q -v ON_ERROR_STOP=1 < "$DUMPS/$db.sql" > /dev/null
  echo "Loaded $db"
done

RABBIT_POD=$(kubectl get pod -n "$NAMESPACE" -l app.kubernetes.io/name=rabbitmq -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || true)
if [ -n "$RABBIT_POD" ]; then
  echo "==> Purging RabbitMQ queues in $RABBIT_POD..."
  for queue in $(kubectl exec -n "$NAMESPACE" "$RABBIT_POD" -- rabbitmqctl list_queues name -q --no-table-headers 2>/dev/null || true); do
    kubectl exec -n "$NAMESPACE" "$RABBIT_POD" -- rabbitmqctl purge_queue "$queue" -q > /dev/null || true
  done
fi

echo "==> Scaling backend deployments back to 1 replica..."
kubectl scale deployment -n "$NAMESPACE" $SERVICES --replicas=1
for s in $SERVICES; do
  kubectl rollout status -n "$NAMESPACE" "deployment/$s" --timeout=240s
done

echo "==> Mock data loaded successfully in Kubernetes ($NAMESPACE)."
