#!/bin/bash
PASS=true
NS="webteam"
DEP="nginx-frontend"

if kubectl get deployment "$DEP" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Deployment '$DEP' exists in namespace '$NS'."
else
    echo "  [FAIL] Deployment '$DEP' not found in namespace '$NS'."
    exit 1
fi

SURGE=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}')
UNAVAIL=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}')
[ "$SURGE" = "5%" ] && [ "$UNAVAIL" = "5%" ] && echo "  [PASS] RollingUpdate maxSurge=5%, maxUnavailable=5%." || { echo "  [FAIL] maxSurge='$SURGE', maxUnavailable='$UNAVAIL' (expected 5%/5%)."; PASS=false; }

IMG=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image}')
[ "$IMG" = "devopstechtales/ckad-exam-questions:1.14.7" ] && echo "  [PASS] Image rolled back to 'devopstechtales/ckad-exam-questions:1.14.7'." || { echo "  [FAIL] Image='$IMG' (expected 'devopstechtales/ckad-exam-questions:1.14.7')."; PASS=false; }

REV_COUNT=$(kubectl rollout history deployment/"$DEP" -n "$NS" 2>/dev/null | grep -cE '^[0-9]+' || true)
[ "${REV_COUNT:-0}" -ge 2 ] && echo "  [PASS] Rollout history has $REV_COUNT revisions (upgrade + rollback recorded)." || { echo "  [FAIL] Rollout history has only $REV_COUNT revision(s) (expected >= 2)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 6 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 6 FAILED!"; exit 1; }
