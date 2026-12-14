#!/bin/bash
# ============================================================
# CKAD Practice | Q03: Canary Deployment
# setup_q03_problem_scenario.sh
# Deploys stable-falcon-deployment (5 replicas) + Service
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="swift-birds"
MANIFEST_DIR="$HOME/ckad/swift-birds"

echo ""
echo "==========================================="
echo " CKAD Q03 — Setting up Canary Deployment scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - canary-falcon-deployment (created by solution)
# - stable-falcon-deployment replica count (scaled by solution)
# - canary manifest file (created by solution)
# Everything else below is applied idempotently.
echo "[0/5] Reverting any previous solution changes..."
kubectl delete deployment canary-falcon-deployment -n "$NAMESPACE" --ignore-not-found
rm -f "$MANIFEST_DIR/canary-falcon-deployment.yaml"
if kubectl get deployment stable-falcon-deployment -n "$NAMESPACE" &>/dev/null; then
  kubectl scale deployment stable-falcon-deployment -n "$NAMESPACE" --replicas=5
fi
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/5] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the manifest directory + stable deployment file ──
echo "[2/5] Writing manifest file to $MANIFEST_DIR..."
mkdir -p "$MANIFEST_DIR"

cat <<EOF > "$MANIFEST_DIR/stable-falcon-deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: stable-falcon-deployment
  namespace: $NAMESPACE
spec:
  replicas: 5
  selector:
    matchLabels:
      app: falcon
  template:
    metadata:
      labels:
        app: falcon
    spec:
      containers:
      - name: falcon
        image: devopstechtales/ckad-exam-questions:canary
        command:
        - sh
        - -c
        - while true; do echo 'Falcon App Running'; sleep 30; done
        imagePullPolicy: IfNotPresent
EOF
echo "  Manifest written."

# ── Step 3: Apply the stable deployment ─────────────────────────
echo "[3/5] Applying stable-falcon-deployment..."
kubectl apply -f "$MANIFEST_DIR/stable-falcon-deployment.yaml"

echo "  Waiting for pods to be Ready..."
kubectl wait --for=condition=ready pod -l app=falcon -n "$NAMESPACE" --timeout=120s
echo "  Pods Ready."

# ── Step 4: Create the Service ──────────────────────────────────
echo "[4/5] Applying falcon-service..."
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: falcon-service
  namespace: $NAMESPACE
spec:
  selector:
    app: falcon
  ports:
  - port: 80
    targetPort: 80
EOF
echo "  Service ready."

# ── Step 5: Verify ────────────────────────────────────────────────
echo "[5/5] Verifying resources..."
kubectl get deployment -n "$NAMESPACE"
kubectl get svc -n "$NAMESPACE"
kubectl get pods -n "$NAMESPACE"

echo ""
echo "✅ Q03 scenario is ready!"
echo ""
echo "   5 pods running from stable-falcon-deployment."
echo "   No canary-falcon-deployment exists yet."
echo "   Manifest available at: $MANIFEST_DIR/stable-falcon-deployment.yaml"
echo "   Now go fix it! 💪"
echo ""
