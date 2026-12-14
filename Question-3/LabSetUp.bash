#!/bin/bash
# ============================================================
# CKAD Practice | Q03: RBAC - ServiceAccount & Role Binding
# setup_q03_problem_scenario.sh
# Deploys 3 Roles + scraper Deployment on default ServiceAccount
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="cute-panda"

echo ""
echo "==========================================="
echo " CKAD Q03 — Setting up RBAC scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution creates/changes:
# - ServiceAccount scraper
# - RoleBinding scraper-binding
# - Deployment's serviceAccountName (patched back to default)
# The 3 Roles and the Deployment itself are untouched by the
# solution, so they don't need to be recreated.
echo "[0/4] Reverting any previous solution changes..."
kubectl delete rolebinding scraper-binding -n "$NAMESPACE" --ignore-not-found
kubectl delete serviceaccount scraper -n "$NAMESPACE" --ignore-not-found
if kubectl get deployment scraper -n "$NAMESPACE" &>/dev/null; then
  kubectl patch deployment scraper -n "$NAMESPACE" \
    --type='json' -p='[{"op":"replace","path":"/spec/template/spec/serviceAccountName","value":"default"}]' 2>/dev/null || true
fi
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/4] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create three Roles — only one has correct permissions ──
echo "[2/4] Creating Roles (event-reader, pod-list, pod-logs)..."

kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: event-reader
  namespace: $NAMESPACE
rules:
- apiGroups: [""]
  resources: ["events"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-list
  namespace: $NAMESPACE
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-logs
  namespace: $NAMESPACE
rules:
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get"]
EOF
echo "  Roles created."

# ── Step 3: Create the Deployment on the default ServiceAccount ──
echo "[3/4] Creating scraper Deployment (uses default ServiceAccount)..."

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: scraper
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: scraper
  template:
    metadata:
      labels:
        app: scraper
    spec:
      containers:
      - name: scraper
        image: bitnami/kubectl:latest
        command:
        - sh
        - -c
        - |
          while true; do
            kubectl get pods -n cute-panda
            sleep 10
          done
EOF

echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=scraper -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 4: Verify scenario is broken ──────────────────────────
echo "[4/4] Verifying deployment logs (expect Forbidden error)..."
kubectl get all -n "$NAMESPACE"
sleep 3
kubectl logs -n "$NAMESPACE" deploy/scraper --tail=5 || true

echo ""
echo "✅ Q03 scenario is ready!"
echo ""
echo "   scraper Deployment is running but its default ServiceAccount"
echo "   lacks permission to list pods. 3 Roles exist — only one fits."
echo "   Now go fix it! 💪"
echo ""
