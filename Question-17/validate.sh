#!/bin/bash
PASS=true
NS="rapid-fire"
DEP="alpine-runner"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

CNAME=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].name}')
CIMG=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image}')
PAUSED=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.paused}')

[ "$CNAME" = "core" ] && echo "  [PASS] Container name is 'core'." || { echo "  [FAIL] Container name='$CNAME' (expected 'core')."; PASS=false; }
[ "$CIMG" = "devopstechtales/ckad-exam-questions:core" ] && echo "  [PASS] Container image is 'devopstechtales/ckad-exam-questions:core'." || { echo "  [FAIL] Image='$CIMG' (expected 'devopstechtales/ckad-exam-questions:core')."; PASS=false; }
[ "$PAUSED" != "true" ] && echo "  [PASS] Deployment is unpaused." || { echo "  [FAIL] Deployment is still paused."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' has $READY ready replica(s)." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 17 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 17 FAILED!"; exit 1; }
