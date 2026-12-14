#!/bin/bash
PASS=true
NS="falcon"
DEP="eagle-deployment"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

SA=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.serviceAccountName}')
[ "$SA" = "falcon-sa" ] && echo "  [PASS] Deployment '$DEP' uses ServiceAccount 'falcon-sa'." || { echo "  [FAIL] serviceAccountName='$SA' (expected 'falcon-sa')."; PASS=false; }

CAN_LIST=$(kubectl auth can-i list serviceaccounts --as=system:serviceaccount:${NS}:falcon-sa -n "$NS" 2>/dev/null)
[ "$CAN_LIST" = "yes" ] && echo "  [PASS] ServiceAccount 'falcon-sa' can list serviceaccounts in '$NS'." || { echo "  [FAIL] ServiceAccount 'falcon-sa' cannot list serviceaccounts."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' is ready." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 11 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 11 FAILED!"; exit 1; }
