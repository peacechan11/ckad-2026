#!/bin/bash
# ============================================================
# CKAD Practice | Q10: Add Readiness Probe
# setup_q10_problem_scenario.sh
# Deploys web-probe with no readinessProbe set
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="staging-ops"
DEPLOYMENT="web-probe"

echo ""
echo "==========================================="
echo " CKAD Q10 — Setting up Readiness Probe scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - the readinessProbe added to the container spec
echo "[0/3] Reverting any previous solution changes..."
if kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" &>/dev/null; then
  kubectl patch deployment "$DEPLOYMENT" -n "$NAMESPACE" \
    --type=json \
    -p='[{"op":"remove","path":"/spec/template/spec/containers/0/readinessProbe"}]' 2>/dev/null || true
fi
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the Deployment without a readiness probe ────
echo "[2/3] Creating $DEPLOYMENT Deployment (no readiness probe)..."

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOYMENT
  namespace: $NAMESPACE
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-probe
  template:
    metadata:
      labels:
        app: web-probe
    spec:
      containers:
      - name: web-probe
        image: devopstechtales/ckad-exam-questions:readiness-probe
        ports:
        - containerPort: 80
EOF

echo "  Waiting for pods to be Ready..."
kubectl wait --for=condition=ready pod -l app=web-probe -n "$NAMESPACE" --timeout=120s
echo "  Pods Ready."

# ── Step 3: Verify no readiness probe configured yet ────────────
echo "[3/3] Verifying resources..."
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE"
echo "  Readiness probe check (should be empty):"
kubectl describe deployment "$DEPLOYMENT" -n "$NAMESPACE" | grep -i readiness || echo "  (none configured, as expected)"

echo ""
echo "✅ Q10 scenario is ready!"
echo ""
echo "   $DEPLOYMENT is running with no readiness probe."
echo "   Now go fix it! 💪"
echo ""
