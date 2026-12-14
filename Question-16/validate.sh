#!/bin/bash
PASS=true
NS="secure-zone"
DEP="api-broker"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

UID_VAL=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].securityContext.runAsUser}')
APE_VAL=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}')
CAP_VAL=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities.add[*]}')

[ "$UID_VAL" = "30000" ] && echo "  [PASS] runAsUser=30000." || { echo "  [FAIL] runAsUser='$UID_VAL' (expected 30000)."; PASS=false; }
[ "$APE_VAL" = "false" ] && echo "  [PASS] allowPrivilegeEscalation=false." || { echo "  [FAIL] allowPrivilegeEscalation='$APE_VAL' (expected false)."; PASS=false; }
[[ "$CAP_VAL" == *"NET_BIND_SERVICE"* ]] && echo "  [PASS] capabilities.add includes NET_BIND_SERVICE." || { echo "  [FAIL] capabilities.add='$CAP_VAL' (expected NET_BIND_SERVICE)."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' is ready." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 16 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 16 FAILED!"; exit 1; }
