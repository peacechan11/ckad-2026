#!/bin/bash
# ============================================================
# CKAD Practice | Q12: Move Hardcoded Secrets to a Secret
# setup_q12_problem_scenario.sh
# Deploys postgres-db with hardcoded env vars, no Secret exists
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="data-layer"
DEPLOYMENT="postgres-db"

echo ""
echo "==========================================="
echo " CKAD Q12 — Setting up Secrets scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution creates/changes:
# - Secret postgres-creds (created by solution → deleted)
# - Deployment env vars (switched to secretKeyRef by solution →
#   Step 2 below re-applies the full Deployment with hardcoded
#   values, which overwrites any valueFrom edits in one shot)
echo "[0/2] Reverting any previous solution changes..."
kubectl delete secret postgres-creds -n "$NAMESPACE" --ignore-not-found
echo "  Reverted (Secret removed; Deployment env reset in next step)."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/2] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Apply Deployment with hardcoded env vars ────────────
echo "[2/2] Applying $DEPLOYMENT with hardcoded env vars..."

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
      app: postgres-db
  template:
    metadata:
      labels:
        app: postgres-db
    spec:
      containers:
      - name: postgres-db
        image: postgres:15
        env:
        - name: POSTGRES_USER
          value: "admin"
        - name: POSTGRES_DB
          value: "myappdb"
        - name: POSTGRES_PASSWORD
          value: "S3cur3P@ss!"
EOF

echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=postgres-db -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

echo "  Verifying hardcoded values are visible..."
kubectl describe deployment "$DEPLOYMENT" -n "$NAMESPACE" | grep -A6 "Environment"

echo ""
echo "✅ Q12 scenario is ready!"
echo ""
echo "   postgres-db is running with hardcoded credentials in env vars."
echo "   No postgres-creds Secret exists yet."
echo "   Now go fix it! 💪"
echo ""
