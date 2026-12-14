#!/bin/bash
PASS=true
NS="pod-resources"
DEP="nginx-resources"
RQ="pod-resources-quota"

REQ_CPU=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}' 2>/dev/null)
REQ_MEM=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' 2>/dev/null)
LIM_CPU=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' 2>/dev/null)
LIM_MEM=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}' 2>/dev/null)

[ "$REQ_CPU" = "30m" ] && [ "$REQ_MEM" = "38Mi" ] && echo "  [PASS] Requests set to 30m CPU, 38Mi memory." || { echo "  [FAIL] Requests='$REQ_CPU'/'$REQ_MEM' (expected 30m/38Mi)."; PASS=false; }
[ "$LIM_CPU" = "60m" ] && [ "$LIM_MEM" = "76Mi" ] && echo "  [PASS] Limits set to 60m CPU, 76Mi memory." || { echo "  [FAIL] Limits='$LIM_CPU'/'$LIM_MEM' (expected 60m/76Mi)."; PASS=false; }

RQ_CPU=$(kubectl get resourcequota "$RQ" -n "$NS" -o jsonpath='{.spec.hard.limits\.cpu}' 2>/dev/null)
RQ_MEM=$(kubectl get resourcequota "$RQ" -n "$NS" -o jsonpath='{.spec.hard.limits\.memory}' 2>/dev/null)
[ "$RQ_CPU" = "60m" ] && [ "$RQ_MEM" = "76Mi" ] && echo "  [PASS] ResourceQuota hard limits set to 60m CPU, 76Mi memory." || { echo "  [FAIL] ResourceQuota hard='$RQ_CPU'/'$RQ_MEM' (expected 60m/76Mi)."; PASS=false; }

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' has $READY ready replica(s)." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 15 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 15 FAILED!"; exit 1; }
