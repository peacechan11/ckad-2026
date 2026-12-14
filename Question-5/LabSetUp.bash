#!/bin/bash
# ============================================================
# CKAD Practice | Q05: Debug Service & Ingress Misconfiguration
# setup_q05_problem_scenario.sh
# Deploys web-server + broken Service/Ingress (selector/port/name bugs)
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="app-routing"
MANIFEST_DIR="$HOME/ckad/app-routing"
HOSTNAME_ENTRY="web-app.local"

echo ""
echo "==========================================="
echo " CKAD Q05 — Setting up Service/Ingress debug scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution fixes: the Service
# and Ingress manifest files. Rewriting them back to the buggy
# versions and re-applying is enough — no need to touch Traefik
# or the Deployment, which the solution never modifies.
echo "[0/6] Reverting any previous solution changes..."
mkdir -p "$MANIFEST_DIR"

cat <<EOF > "$MANIFEST_DIR/service.yaml"
apiVersion: v1
kind: Service
metadata:
  name: web-server-svc
  namespace: $NAMESPACE
spec:
  selector:
    app: web-backend
  ports:
  - protocol: TCP
    port: 80
    targetPort: 8080
EOF

cat <<EOF > "$MANIFEST_DIR/ingress.yaml"
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web-ingress
  namespace: $NAMESPACE
spec:
  ingressClassName: traefik
  rules:
  - host: $HOSTNAME_ENTRY
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-backend-svc
            port:
              number: 80
EOF

if kubectl get namespace "$NAMESPACE" &>/dev/null; then
  kubectl apply -f "$MANIFEST_DIR/service.yaml"
  kubectl apply -f "$MANIFEST_DIR/ingress.yaml"
fi
echo "  Reverted to buggy state."

# ── Step 1: Install helm (skip if already installed) ─────────
echo "[1/6] Checking/Installing helm..."
if ! command -v helm &>/dev/null; then
  curl -fsSL -o /tmp/get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4
  chmod 700 /tmp/get_helm.sh
  /tmp/get_helm.sh
  echo "  helm installed."
else
  echo "  helm already installed, skipping."
fi

# ── Step 2: Install Traefik (skip if already installed) ───────
echo "[2/6] Checking/Installing Traefik..."
kubectl create namespace traefik --dry-run=client -o yaml | kubectl apply -f -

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

# ── Step 3: Add hosts entry ────────────────────────────────────
echo "[3/6] Adding $HOSTNAME_ENTRY to /etc/hosts..."
NODE_IP=$(kubectl get nodes -o wide | grep control-plane | awk '{print $6}')
sudo sed -i "/${HOSTNAME_ENTRY}/d" /etc/hosts
echo "$NODE_IP $HOSTNAME_ENTRY" | sudo tee -a /etc/hosts >/dev/null
echo "  Hosts entry added: $NODE_IP $HOSTNAME_ENTRY"

# ── Step 4: Create namespace + Deployment (correct, do not touch) ──
echo "[4/6] Ensuring namespace and web-server Deployment..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF > "$MANIFEST_DIR/deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-server
  namespace: $NAMESPACE
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-server
  template:
    metadata:
      labels:
        app: web-server
    spec:
      containers:
      - name: web-server
        image: devopstechtales/ckad-exam-questions:ingress-web-server
        ports:
        - containerPort: 80
EOF

kubectl apply -f "$MANIFEST_DIR/deployment.yaml"

echo "  Waiting for pods to be Ready..."
kubectl wait --for=condition=ready pod -l app=web-server -n "$NAMESPACE" --timeout=120s
echo "  Pods Ready."

# ── Step 5: Re-apply broken Service + Ingress ──────────────────
echo "[5/6] Applying broken Service and Ingress..."
kubectl apply -f "$MANIFEST_DIR/service.yaml"
kubectl apply -f "$MANIFEST_DIR/ingress.yaml"
echo "  Applied (intentionally broken)."

# ── Step 6: Verify scenario is broken ──────────────────────────
echo "[6/6] Verifying scenario is broken..."
kubectl get deployment,svc,ingress -n "$NAMESPACE"
echo "  Testing curl (expected to fail/error):"
curl -sL -m 5 "http://${HOSTNAME_ENTRY}" || echo "  (as expected — request failed)"

echo ""
echo "✅ Q05 scenario is ready!"
echo ""
echo "   web-server Deployment is healthy (do not modify it)."
echo "   Service and Ingress have intentional bugs."
echo "   Manifests at: $MANIFEST_DIR/"
echo "   Now go fix it! 💪"
echo ""
