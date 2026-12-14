#!/bin/bash
PASS=true
NS="cute-panda"

if kubectl get sa scraper -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] ServiceAccount 'scraper' exists in namespace '$NS'."
else
    echo "  [FAIL] ServiceAccount 'scraper' not found in namespace '$NS'."
    PASS=false
fi

DEP_SA=$(kubectl get deployment scraper -n "$NS" -o jsonpath='{.spec.template.spec.serviceAccountName}' 2>/dev/null)
[ "$DEP_SA" = "scraper" ] && echo "  [PASS] Deployment 'scraper' uses ServiceAccount 'scraper'." || { echo "  [FAIL] Deployment serviceAccountName='$DEP_SA' (expected 'scraper')."; PASS=false; }

CAN_LIST=$(kubectl auth can-i list pods --as=system:serviceaccount:${NS}:scraper -n "$NS" 2>/dev/null)
[ "$CAN_LIST" = "yes" ] && echo "  [PASS] ServiceAccount 'scraper' can list pods in '$NS'." || { echo "  [FAIL] ServiceAccount 'scraper' cannot list pods in '$NS'."; PASS=false; }

READY=$(kubectl get deployment scraper -n "$NS" -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment 'scraper' has ready replica(s)." || { echo "  [FAIL] Deployment 'scraper' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 3 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 3 FAILED!"; exit 1; }
