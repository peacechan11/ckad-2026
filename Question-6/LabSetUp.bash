#!/bin/bash
# ============================================================
# CKAD Practice | Q06: Upgrade and Rollback
# setup_q06_problem_scenario.sh
# Deploys nginx-frontend on image 1.14.7, no custom strategy,
# no rollout history — clean slate for the rollout/rollback task
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="webteam"
DEPLOYMENT="nginx-frontend"
OLD_IMAGE="devopstechtales/ckad-exam-questions:1.14.7"

echo ""
echo "==========================================="
echo " CKAD Q06 — Setting up Upgrade/Rollback scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# The task itself is about mutating strategy, image, and rollout
# history — all of which live inside the Deployment object and
# its ReplicaSet history. The only reliable way to reset all of
# that (strategy patch + image + revisions) is to delete and
# recreate the Deployment fresh — this is fast since it's a
# single object, not a full namespace teardown.
echo "[0/3] Reverting any previous solution changes..."
kubectl delete deployment "$DEPLOYMENT" -n "$NAMESPACE" --ignore-not-found
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the Deployment on the old image ─────────────
echo "[2/3] Creating $DEPLOYMENT on $OLD_IMAGE..."
kubectl create deployment "$DEPLOYMENT" \
  --image="$OLD_IMAGE" \
  --namespace="$NAMESPACE" \
  --replicas=1

echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app="$DEPLOYMENT" -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 3: Verify ────────────────────────────────────────────────
echo "[3/3] Verifying resources..."
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE"
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'

echo ""
echo "✅ Q06 scenario is ready!"
echo ""
echo "   $DEPLOYMENT is running on $OLD_IMAGE"
echo "   No custom rolling update strategy set. No rollout history yet."
echo "   Now go fix it! 💪"
echo ""
