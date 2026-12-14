#!/bin/bash
# ============================================================
# CKAD Practice | Q17: Modify Container Name and Image (Paused Deployment)
# setup_q17_problem_scenario.sh
# Deploys alpine-runner (container "fun", image ":fun"), then
# pauses the Deployment to simulate the exam condition
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="rapid-fire"
DEPLOYMENT="alpine-runner"

echo ""
echo "==========================================="
echo " CKAD Q17 — Setting up Paused Deployment scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - container name (core → back to fun)
# - container image (:core → back to :fun)
# - paused field (false → back to true)
# Re-applying the original Deployment below handles the container
# name/image revert; the paused patch is re-applied separately
# since `paused` lives outside the pod template and isn't touched
# by a template-only apply.
echo "[0/1] Reverting any previous solution changes..."
echo "  (handled by Steps 1–3 below — apply + re-pause)"

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create/reset the Deployment (container: fun, image: :fun) ──
echo "[2/3] Applying $DEPLOYMENT (container 'fun', image ':fun')..."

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
      app: alpine-runner
  template:
    metadata:
      labels:
        app: alpine-runner
    spec:
      containers:
      - name: fun
        image: devopstechtales/ckad-exam-questions:fun
        command:
        - sh
        - -c
        - while true; do echo 'Container Running'; sleep 600; done
        imagePullPolicy: IfNotPresent
EOF

sleep 5
echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=alpine-runner -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 3: Pause the Deployment to simulate exam condition ────
echo "[3/3] Pausing $DEPLOYMENT..."
kubectl patch deployment "$DEPLOYMENT" -n "$NAMESPACE" \
  -p '{"spec":{"paused": true}}'

echo "  Verifying..."
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE"
kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" -o jsonpath='{.spec.paused}{"\n"}'

echo ""
echo "✅ Q17 scenario is ready!"
echo ""
echo "   $DEPLOYMENT is running (container: fun, image: :fun) and PAUSED."
echo "   Now go fix it! 💪"
echo ""
