#!/bin/bash
PASS=true
NS="sandstone"
DEP="legacy-web"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "$READY" = "2" ] && echo "  [PASS] Deployment '$DEP' has 2/2 ready replicas." || { echo "  [FAIL] readyReplicas='$READY' (expected 2)."; PASS=false; }

if grep -q "apiVersion: apps/v1" "$HOME/ckad/legacy-app/app.yaml" 2>/dev/null; then
    echo "  [PASS] '$HOME/ckad/legacy-app/app.yaml' uses 'apiVersion: apps/v1'."
else
    echo "  [FAIL] '$HOME/ckad/legacy-app/app.yaml' does not use 'apiVersion: apps/v1'."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 9 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 9 FAILED!"; exit 1; }
