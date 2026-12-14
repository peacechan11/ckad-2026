#!/bin/bash
# ============================================================
# CKAD Practice | Q08: Scale, Label & Expose Deployment
# setup_q08_problem_scenario.sh
# Deploys web-frontend (1 replica, no tier label), no Service
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="app-team"
DEPLOYMENT="web-frontend"

echo ""
echo "==========================================="
echo " CKAD Q08 — Setting up Scale/Label/Expose scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - replica count (scaled to 3 by solution → back to 1)
# - tier: proxy label on the pod template (added by solution → removed)
# - gateway Service (created by solution → deleted)
echo "[0/3] Reverting any previous solution changes..."
kubectl delete service gateway -n "$NAMESPACE" --ignore-not-found
if kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" &>/dev/null; then
  kubectl scale deployment "$DEPLOYMENT" -n "$NAMESPACE" --replicas=1
  kubectl patch deployment "$DEPLOYMENT" -n "$NAMESPACE" \
    --type=json \
    -p='[{"op":"remove","path":"/spec/template/metadata/labels/tier"}]' 2>/dev/null || true
fi
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the Deployment ───────────────────────────────
echo "[2/3] Creating $DEPLOYMENT Deployment (1 replica)..."

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOYMENT
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web-frontend
  template:
    metadata:
      labels:
        app: web-frontend
    spec:
      containers:
      - name: web-frontend
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Web Frontend Running'; sleep 10; done
        ports:
        - containerPort: 81
EOF

echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=web-frontend -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 3: Verify ────────────────────────────────────────────────
echo "[3/3] Verifying resources..."
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE"
kubectl get pods -n "$NAMESPACE" --show-labels

echo ""
echo "✅ Q08 scenario is ready!"
echo ""
echo "   $DEPLOYMENT running with 1 replica, no tier label, no Service."
echo "   Now go fix it! 💪"
echo ""
