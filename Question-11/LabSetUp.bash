#!/bin/bash
# ============================================================
# CKAD Practice | Q11: RBAC - Find Correct ServiceAccount
# setup_q11_problem_scenario.sh
# Deploys falcon-sa (correct, list perms) + web-sa (watch only),
# eagle-deployment starts on default SA (forbidden)
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="falcon"
MANIFEST_DIR="/ckad/falcon-ops"

echo ""
echo "==========================================="
echo " CKAD Q11 — Setting up RBAC scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes: the
# eagle-deployment manifest (solution adds serviceAccountName).
# ServiceAccounts, Roles, and RoleBindings are untouched by the
# solution, so they don't need to be recreated.
echo "[0/4] Reverting any previous solution changes..."
if [ -f "$MANIFEST_DIR/eagle-deployment.yaml" ] && kubectl get namespace "$NAMESPACE" &>/dev/null; then
  cat <<EOF > "$MANIFEST_DIR/eagle-deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eagle-deployment
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: eagle
  template:
    metadata:
      labels:
        app: eagle
    spec:
      # no serviceAccountName set - uses default SA
      containers:
      - name: eagle
        image: bitnami/kubectl:latest
        command:
        - sh
        - -c
        - |
          while true; do
            kubectl get serviceaccounts -n falcon
            sleep 10
          done
EOF
  kubectl apply -f "$MANIFEST_DIR/eagle-deployment.yaml"
fi
echo "  Reverted."

# ── Step 1: Create namespace and directory ─────────────────────
echo "[1/4] Ensuring namespace '$NAMESPACE' and manifest dir exist..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
sudo mkdir -p "$MANIFEST_DIR"
sudo chown "$(id -u):$(id -g)" "$MANIFEST_DIR"
echo "  Ready."

# ── Step 2: Create ServiceAccounts, Roles, RoleBindings ─────────
echo "[2/4] Creating ServiceAccounts, Roles, RoleBindings..."

kubectl create serviceaccount falcon-sa -n "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
kubectl create serviceaccount web-sa -n "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: falcon-role
  namespace: $NAMESPACE
rules:
- apiGroups: [""]
  resources: ["pods", "serviceaccounts", "deployments"]
  verbs: ["get", "list"]        # has list permission
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: web-role
  namespace: $NAMESPACE
rules:
- apiGroups: [""]
  resources: ["pods", "serviceaccounts", "deployments"]
  verbs: ["watch"]              # only watch - not enough
EOF

kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: falcon-rolebinding
  namespace: $NAMESPACE
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: falcon-role
subjects:
- kind: ServiceAccount
  name: falcon-sa
  namespace: $NAMESPACE
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: web-rolebinding
  namespace: $NAMESPACE
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: web-role
subjects:
- kind: ServiceAccount
  name: web-sa
  namespace: $NAMESPACE
EOF
echo "  Created."

# ── Step 3: Create eagle-deployment on default SA ───────────────
echo "[3/4] Writing and applying eagle-deployment.yaml (default SA)..."

cat <<EOF > "$MANIFEST_DIR/eagle-deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eagle-deployment
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: eagle
  template:
    metadata:
      labels:
        app: eagle
    spec:
      # no serviceAccountName set - uses default SA
      containers:
      - name: eagle
        image: bitnami/kubectl:latest
        command:
        - sh
        - -c
        - |
          while true; do
            kubectl get serviceaccounts -n falcon
            sleep 10
          done
EOF

kubectl apply -f "$MANIFEST_DIR/eagle-deployment.yaml"

echo "  Waiting for pod to be Ready..."
kubectl wait --for=condition=ready pod -l app=eagle -n "$NAMESPACE" --timeout=120s
echo "  Pod Ready."

# ── Step 4: Verify scenario is broken ──────────────────────────
echo "[4/4] Verifying deployment logs (expect Forbidden error)..."
kubectl get all -n "$NAMESPACE"
sleep 3
kubectl logs -n "$NAMESPACE" deploy/eagle-deployment --tail=5 || true

echo ""
echo "✅ Q11 scenario is ready!"
echo ""
echo "   eagle-deployment is running on the default ServiceAccount"
echo "   and cannot list serviceaccounts. Two SAs/Roles exist —"
echo "   only falcon-sa (bound to falcon-role) has the right perms."
echo "   Manifest at: $MANIFEST_DIR/eagle-deployment.yaml"
echo "   Now go fix it! 💪"
echo ""
