#!/bin/bash
PASS=true
NS="netpol-lab"
POD="app-connector"

if kubectl get pod "$POD" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Pod '$POD' exists in namespace '$NS'."
else
    echo "  [FAIL] Pod '$POD' not found in namespace '$NS'."
    exit 1
fi

FE_LBL=$(kubectl get pod "$POD" -n "$NS" -o jsonpath='{.metadata.labels.frontend-access}')
[ "$FE_LBL" = "true" ] && echo "  [PASS] Label 'frontend-access=true' is set." || { echo "  [FAIL] frontend-access='$FE_LBL' (expected 'true')."; PASS=false; }

DS_LBL=$(kubectl get pod "$POD" -n "$NS" -o jsonpath='{.metadata.labels.datastore-access}')
[ "$DS_LBL" = "true" ] && echo "  [PASS] Label 'datastore-access=true' is set." || { echo "  [FAIL] datastore-access='$DS_LBL' (expected 'true')."; PASS=false; }

ALL_LBL=$(kubectl get pod "$POD" -n "$NS" -o jsonpath='{.metadata.labels.all-access}')
[ -z "$ALL_LBL" ] && echo "  [PASS] Label 'all-access' is not set." || { echo "  [FAIL] Unexpected label 'all-access=$ALL_LBL' found."; PASS=false; }

NP_COUNT=$(kubectl get networkpolicy -n "$NS" --no-headers 2>/dev/null | wc -l | tr -d ' ')
[ "$NP_COUNT" = "4" ] && echo "  [PASS] Existing 4 NetworkPolicies intact." || { echo "  [FAIL] NetworkPolicy count=$NP_COUNT (expected 4)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 2 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 2 FAILED!"; exit 1; }
