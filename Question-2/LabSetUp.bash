#!/bin/bash
# ============================================================
# CKAD Practice | Q02: NetworkPolicy - Pod Label Access
# setup_q02_problem_scenario.sh
# Deploys 4 pods + 4 NetworkPolicies, app-connector unlabeled
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="netpol-lab"

echo ""
echo "==========================================="
echo " CKAD Q02 — Setting up NetworkPolicy scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution changes (labels on
# app-connector). Everything else below is applied idempotently,
# so re-running this script is quick — no namespace delete/recreate.
echo "[0/4] Reverting any previous solution changes..."
if kubectl get pod app-connector -n "$NAMESPACE" &>/dev/null; then
  kubectl label pod app-connector -n "$NAMESPACE" frontend-access- datastore-access- --overwrite 2>/dev/null || true
  echo "  app-connector labels reset."
else
  echo "  Nothing to revert (first run)."
fi

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/4] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Create the four Pods ───────────────────────────────
echo "[2/4] Creating Pods (frontend, datastore, app-connector, extra-pod)..."

kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: frontend
  namespace: $NAMESPACE
  labels:
    app: frontend
    item: netpol-lab
spec:
  containers:
  - name: frontend
    image: devopstechtales/ckad-exam-questions:netpol-fe
---
apiVersion: v1
kind: Pod
metadata:
  name: datastore
  namespace: $NAMESPACE
  labels:
    app: datastore
    item: netpol-lab
spec:
  containers:
  - name: datastore
    image: devopstechtales/ckad-exam-questions:netpol-datastore
---
apiVersion: v1
kind: Pod
metadata:
  name: app-connector
  namespace: $NAMESPACE
  labels:
    app: app-connector
    item: netpol-lab
spec:
  containers:
  - name: app-connector
    image: devopstechtales/ckad-exam-questions:netpol-app-connector
---
apiVersion: v1
kind: Pod
metadata:
  name: extra-pod
  namespace: $NAMESPACE
  labels:
    app: extra-pod
    item: netpol-lab
spec:
  containers:
  - name: extra-pod
    image: devopstechtales/ckad-exam-questions:netpol-extra-pod
EOF

echo "  Waiting for all pods to be Ready..."
kubectl wait --for=condition=ready pod --all -n "$NAMESPACE" --timeout=120s
echo "  All pods Ready."

# ── Step 3: Create the NetworkPolicies ─────────────────────────
echo "[3/4] Creating NetworkPolicies..."

kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: access-frontend
  namespace: $NAMESPACE
spec:
  podSelector:
    matchLabels:
      app: frontend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          frontend-access: "true"
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: access-datastore
  namespace: $NAMESPACE
spec:
  podSelector:
    matchLabels:
      app: datastore
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          datastore-access: "true"
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: all-access
  namespace: $NAMESPACE
spec:
  podSelector:
    matchLabels:
      all-access: "true"
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - {}
  egress:
  - {}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: $NAMESPACE
spec:
  podSelector: {}
  policyTypes:
  - Ingress
EOF

echo "  NetworkPolicies created."

# ── Step 4: Verify ──────────────────────────────────────────────
echo "[4/4] Verifying resources..."
kubectl get pods -n "$NAMESPACE" --show-labels
kubectl get networkpolicy -n "$NAMESPACE"

echo ""
echo "✅ Q02 scenario is ready!"
echo ""
echo "   3 pods to consider: frontend, datastore, app-connector"
echo "   app-connector currently has NO access labels."
echo "   Now go fix it! 💪"
echo ""
