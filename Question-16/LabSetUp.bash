#!/bin/bash
# ============================================================
# CKAD Practice | Q16: Container SecurityContext
# setup_q16_problem_scenario.sh
# Deploys api-broker with no securityContext set
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="secure-zone"
MANIFEST_DIR="/ckad/secure-zone-ops"

echo ""
echo "==========================================="
echo " CKAD Q16 — Setting up SecurityContext scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes: the
# api-broker manifest file (solution adds securityContext).
echo "[0/3] Reverting any previous solution changes..."
sudo mkdir -p "$MANIFEST_DIR"
sudo chown "$(id -u):$(id -g)" "$MANIFEST_DIR"

cat <<EOF > "$MANIFEST_DIR/api-broker.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-broker
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api-broker
  template:
    metadata:
      labels:
        app: api-broker
    spec:
      containers:
      - name: api-broker
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Broker Running'; sleep 10; done
EOF

if kubectl get namespace "$NAMESPACE" &>/dev/null; then
  kubectl apply -f "$MANIFEST_DIR/api-broker.yaml"
  sleep 5
fi
echo "  Reverted to no-securityContext state."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Apply the Deployment ────────────────────────────────
echo "[2/3] Applying api-broker Deployment..."
kubectl apply -f "$MANIFEST_DIR/api-broker.yaml"
sleep 5
echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=api-broker -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 3: Verify no securityContext configured yet ────────────
echo "[3/3] Verifying resources..."
kubectl get deployment api-broker -n "$NAMESPACE"
echo "  SecurityContext check (should be empty):"
kubectl describe deployment api-broker -n "$NAMESPACE" | grep -A5 "Security" || echo "  (none configured, as expected)"

echo ""
echo "✅ Q16 scenario is ready!"
echo ""
echo "   api-broker is running with no securityContext set."
echo "   Manifest at: $MANIFEST_DIR/api-broker.yaml"
echo "   Now go fix it! 💪"
echo ""
