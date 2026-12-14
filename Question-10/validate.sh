#!/bin/bash
PASS=true
NS="staging-ops"
DEP="web-probe"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

RP_PATH=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}')
RP_PORT=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.port}')
RP_DELAY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.initialDelaySeconds}')
RP_PERIOD=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.periodSeconds}')

[ "$RP_PATH" = "/healthz/return200" ] && echo "  [PASS] readinessProbe path='/healthz/return200'." || { echo "  [FAIL] path='$RP_PATH' (expected '/healthz/return200')."; PASS=false; }
[ "$RP_PORT" = "80" ] && echo "  [PASS] readinessProbe port=80." || { echo "  [FAIL] port='$RP_PORT' (expected 80)."; PASS=false; }
[ "$RP_DELAY" = "15" ] && echo "  [PASS] initialDelaySeconds=15." || { echo "  [FAIL] initialDelaySeconds='$RP_DELAY' (expected 15)."; PASS=false; }
[ "$RP_PERIOD" = "20" ] && echo "  [PASS] periodSeconds=20." || { echo "  [FAIL] periodSeconds='$RP_PERIOD' (expected 20)."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' has $READY ready replica(s)." || { echo "  [FAIL] Deployment '$DEP' has no ready replicas."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 10 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 10 FAILED!"; exit 1; }
