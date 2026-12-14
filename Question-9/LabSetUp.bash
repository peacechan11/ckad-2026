#!/bin/bash
# ============================================================
# CKAD Practice | Q09: Fix Deprecated API & Deploy
# setup_q09_problem_scenario.sh
# Writes app.yaml with extensions/v1beta1 apiVersion (invalid on
# this cluster) — nothing gets deployed until the user fixes it
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="sandstone"
MANIFEST_DIR="$HOME/ckad/legacy-app"

echo ""
echo "==========================================="
echo " CKAD Q09 — Setting up API deprecation scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes:
# - the app.yaml manifest (fixed apiVersion + selector by solution)
# - the legacy-web Deployment (created once the manifest is fixed)
echo "[0/3] Reverting any previous solution changes..."
kubectl delete deployment legacy-web -n "$NAMESPACE" --ignore-not-found
echo "  Reverted."

# ── Step 1: Create namespace and directory ─────────────────────
echo "[1/3] Ensuring namespace '$NAMESPACE' and manifest dir exist..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
mkdir -p "$MANIFEST_DIR"
echo "  Ready."

# ── Step 2: Write the manifest with deprecated API ──────────────
echo "[2/3] Writing app.yaml with deprecated apiVersion..."

cat <<EOF > "$MANIFEST_DIR/app.yaml"
apiVersion: extensions/v1beta1
kind: Deployment
metadata:
  name: legacy-web
  namespace: $NAMESPACE
spec:
  replicas: 2
  template:
    metadata:
      labels:
        app: legacy-web
    spec:
      containers:
      - name: legacy-web
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Legacy App Running'; sleep 10; done
        ports:
        - containerPort: 80
EOF
echo "  Manifest written."

# ── Step 3: Confirm apply fails as expected ─────────────────────
echo "[3/3] Verifying scenario is broken (apply should fail)..."
kubectl apply -f "$MANIFEST_DIR/app.yaml" || echo "  (as expected — apply failed due to deprecated API)"

echo ""
echo "✅ Q09 scenario is ready!"
echo ""
echo "   Manifest at: $MANIFEST_DIR/app.yaml uses extensions/v1beta1."
echo "   No legacy-web Deployment exists yet."
echo "   Now go fix it! 💪"
echo ""
