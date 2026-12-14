#!/bin/bash
# ============================================================
# CKAD Practice | Q13: Fix LimitRange Memory Violation
# setup_q13_problem_scenario.sh
# Deploys LimitRange (max 60Mi) + cache-db requesting 50Mi/80Mi
# (exceeds max) — pods fail to start until fixed
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="ironclad"
MANIFEST_DIR="$HOME/ckad/ironclad-ops"

echo ""
echo "==========================================="
echo " CKAD Q13 — Setting up LimitRange scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes: the
# cache-db manifest file (fixed memory values by solution).
echo "[0/4] Reverting any previous solution changes..."
mkdir -p "$MANIFEST_DIR"

cat <<EOF > "$MANIFEST_DIR/cache-db.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache-db
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cache-db
  template:
    metadata:
      labels:
        app: cache-db
    spec:
      containers:
      - name: cache-db
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Cache Running'; sleep 10; done
        resources:
          requests:
            memory: "50Mi"
          limits:
            memory: "80Mi"
EOF

if kubectl get namespace "$NAMESPACE" &>/dev/null; then
  kubectl apply -f "$MANIFEST_DIR/cache-db.yaml"
fi
echo "  Reverted to broken state."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/4] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the LimitRange ───────────────────────────────
echo "[2/4] Applying LimitRange (max memory 60Mi)..."

kubectl apply -f - <<EOF
apiVersion: v1
kind: LimitRange
metadata:
  name: ironclad-limits
  namespace: $NAMESPACE
spec:
  limits:
  - type: Container
    max:
      memory: "60Mi"
    defaultRequest:
      memory: "8Mi"
    default:
      memory: "16Mi"
EOF
echo "  LimitRange applied."

# ── Step 3: Apply the broken Deployment ─────────────────────────
echo "[3/4] Applying cache-db (memory requests/limits exceed max)..."
kubectl apply -f "$MANIFEST_DIR/cache-db.yaml"
echo "  Applied (intentionally broken)."

# ── Step 4: Verify pods are failing ─────────────────────────────
echo "[4/4] Verifying scenario is broken..."
sleep 3
kubectl get deployment cache-db -n "$NAMESPACE"
kubectl get pods -n "$NAMESPACE"
echo "  Recent events (expect memory limit error):"
kubectl describe pod -n "$NAMESPACE" 2>/dev/null | grep -A5 "Events" || true

echo ""
echo "✅ Q13 scenario is ready!"
echo ""
echo "   cache-db Deployment cannot schedule pods — requests/limits"
echo "   exceed the namespace LimitRange max of 60Mi."
echo "   Manifest at: $MANIFEST_DIR/cache-db.yaml"
echo "   Now go fix it! 💪"
echo ""
