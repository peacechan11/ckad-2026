#!/bin/bash
# ============================================================
# CKAD Practice | Q01: Ingress - Path Rewrite
# setup_q01_problem_scenario.sh
# Deploys Traefik + nginx app/service, no Ingress/Middleware
# Run on: controlplane node
# ============================================================

set -euo pipefail

WORK_DIR="/tmp/ckad-q01-setup"
NAMESPACE="external"
HOSTNAME_ENTRY="external.sterling-web.local"

echo ""
echo "==========================================="
echo " CKAD Q01 — Setting up Ingress scenario..."
echo "==========================================="
echo ""

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

# ── Step 0: Clean any leftover solution artifacts first ───────
# This makes the script idempotent — re-running it always resets
# back to the "problem" state, even if the user already solved it.
echo "[0/6] Clearing any previous solution artifacts (Ingress/Middleware)..."
kubectl delete ingress external-ingress -n "$NAMESPACE" --ignore-not-found
kubectl delete middleware strip-prefix -n "$NAMESPACE" --ignore-not-found 2>/dev/null || true
echo "  Cleared."

# ── Step 1: Install helm (skip if already installed) ─────────
echo "[1/6] Checking/Installing helm..."
if ! command -v helm &>/dev/null; then
  curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4
  chmod 700 get_helm.sh
  ./get_helm.sh
  echo "  helm installed."
else
  echo "  helm already installed, skipping."
fi

# ── Step 2: Create traefik namespace ──────────────────────────
echo "[2/6] Creating traefik namespace..."
kubectl create namespace traefik --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 3: Install Traefik via helm ──────────────────────────
echo "[3/6] Installing Traefik ingress controller..."

helm repo add traefik https://helm.traefik.io/traefik --force-update
helm repo update

cat <<EOF > /tmp/traefik-values.yaml
ports:
  web:
    port: 8000
    hostPort: 80
    containerPort: 8000
    expose:
      default: true

deployment:
  kind: DaemonSet

tolerations:
  - key: "node-role.kubernetes.io/control-plane"
    operator: "Exists"
    effect: "NoSchedule"

affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms:
      - matchExpressions:
        - key: node-role.kubernetes.io/control-plane
          operator: Exists
EOF

if helm status traefik -n traefik &>/dev/null; then
  echo "  Traefik already installed, skipping helm install."
else
  helm install traefik traefik/traefik \
    --namespace traefik \
    --values /tmp/traefik-values.yaml
fi

echo "  Waiting for Traefik pod to be Ready..."
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/name=traefik -n traefik --timeout=120s || true
echo "  Traefik should be up."

# ── Step 4: Add hosts entry ────────────────────────────────────
echo "[4/6] Adding $HOSTNAME_ENTRY to /etc/hosts..."

NODE_IP=$(kubectl get nodes -o wide | grep control-plane | awk '{print $6}')

sudo sed -i "/${HOSTNAME_ENTRY}/d" /etc/hosts
echo "$NODE_IP $HOSTNAME_ENTRY" | sudo tee -a /etc/hosts >/dev/null
echo "  Hosts entry added: $NODE_IP $HOSTNAME_ENTRY"

# ── Step 5: Create namespace + Deployment + Service ───────────
echo "[5/6] Deploying nginx-app Deployment and nginx-service..."

kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-app
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-app
  template:
    metadata:
      labels:
        app: nginx-app
    spec:
      containers:
      - name: nginx-app
        image: devopstechtales/ckad-exam-questions:ingress-web-server
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
  namespace: $NAMESPACE
spec:
  selector:
    app: nginx-app
  ports:
  - protocol: TCP
    port: 8080
    targetPort: 80
EOF

echo "  Waiting for nginx-app pod to be Ready..."
kubectl wait --for=condition=ready pod \
  -l app=nginx-app -n "$NAMESPACE" --timeout=120s
echo "  nginx-app pod is Ready."

# ── Step 6: Verify ──────────────────────────────────────────────
echo "[6/6] Verifying resources..."
kubectl get all -n "$NAMESPACE"

echo ""
echo "✅ Q01 scenario is ready!"
echo ""
echo "   No Ingress or Middleware exists yet."
echo "   Now go fix them! 💪"
echo ""
