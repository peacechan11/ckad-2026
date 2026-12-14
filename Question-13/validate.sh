#!/bin/bash
PASS=true
NS="ironclad"
DEP="cache-db"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

REQ=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}')
LIM=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')

[ "$REQ" = "15Mi" ] && echo "  [PASS] Memory request is '15Mi'." || { echo "  [FAIL] Memory request='$REQ' (expected '15Mi')."; PASS=false; }
[ "$LIM" = "30Mi" ] && echo "  [PASS] Memory limit is '30Mi' (half of 60Mi max)." || { echo "  [FAIL] Memory limit='$LIM' (expected '30Mi')."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' has $READY ready replica(s)." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 13 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 13 FAILED!"; exit 1; }
