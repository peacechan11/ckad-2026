#!/bin/bash
# ============================================================
# CKAD Practice | Q15: Resource Requests, Limits & ResourceQuota
# setup_q15_problem_scenario.sh
# Deploys ResourceQuota (30m/36Mi) + nginx-resources with no
# resources set — pods fail quota validation until fixed
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="pod-resources"
DEPLOYMENT="nginx-resources"

echo ""
echo "==========================================="
echo " CKAD Q15 — Setting up ResourceQuota scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - Deployment resources (solution adds requests/limits)
# - ResourceQuota hard limits (solution raises them to 60m/76Mi)
# Both are re-applied to their original scenario state below.
echo "[0/4] Reverting any previous solution changes..."
kubectl delete deployment "$DEPLOYMENT" -n "$NAMESPACE" --ignore-not-found
echo "  Reverted (Deployment removed; recreated without resources below)."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/4] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create/reset the ResourceQuota (intentionally low) ──
echo "[2/4] Applying ResourceQuota (limits.cpu=30m, limits.memory=36Mi)..."

kubectl apply -f - <<EOF
apiVersion: v1
kind: ResourceQuota
metadata:
  name: pod-resources-quota
  namespace: $NAMESPACE
spec:
  hard:
    limits.cpu: "30m"
    limits.memory: "36Mi"
EOF
echo "  ResourceQuota applied."

# ── Step 3: Create the Deployment without resource requests/limits ──
echo "[3/4] Creating $DEPLOYMENT (no resources set)..."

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
      app: nginx-resources
  template:
    metadata:
      labels:
        app: nginx-resources
    spec:
      containers:
      - name: nginx-resources
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Running'; sleep 10; done
EOF
echo "  Applied (intentionally broken — no resources set)."

# ── Step 4: Verify pods are failing ─────────────────────────────
echo "[4/4] Verifying scenario is broken..."
sleep 3
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE"
kubectl describe ns "$NAMESPACE"
echo "  ReplicaSet error (expect quota validation failure):"
kubectl describe replicaset -n "$NAMESPACE" 2>/dev/null | grep -A5 "Error" || true

echo ""
echo "✅ Q15 scenario is ready!"
echo ""
echo "   nginx-resources cannot schedule — no cpu/memory limits set,"
echo "   and the namespace ResourceQuota requires them."
echo "   Now go fix it! 💪"
echo ""
