#!/bin/bash
PASS=true
NS="swift-birds"

STABLE_REP=$(kubectl get deployment stable-falcon-deployment -n "$NS" -o jsonpath='{.spec.replicas}' 2>/dev/null)
CANARY_REP=$(kubectl get deployment canary-falcon-deployment -n "$NS" -o jsonpath='{.spec.replicas}' 2>/dev/null)

[ "$STABLE_REP" = "6" ] && echo "  [PASS] stable-falcon-deployment replicas=6 (60%)." || { echo "  [FAIL] stable-falcon-deployment replicas='$STABLE_REP' (expected 6)."; PASS=false; }
[ "$CANARY_REP" = "4" ] && echo "  [PASS] canary-falcon-deployment replicas=4 (40%)." || { echo "  [FAIL] canary-falcon-deployment replicas='$CANARY_REP' (expected 4)."; PASS=false; }

CANARY_LBL=$(kubectl get deployment canary-falcon-deployment -n "$NS" -o jsonpath='{.spec.template.metadata.labels.app}' 2>/dev/null)
[ "$CANARY_LBL" = "falcon" ] && echo "  [PASS] canary-falcon-deployment pods have label 'app=falcon'." || { echo "  [FAIL] canary pod label app='$CANARY_LBL' (expected 'falcon')."; PASS=false; }

EP_COUNT=$(kubectl get endpoints falcon-service -n "$NS" -o jsonpath='{.subsets[0].addresses[*].ip}' 2>/dev/null | wc -w | tr -d ' ')
[ "$EP_COUNT" = "10" ] && echo "  [PASS] Service 'falcon-service' routes to 10 total endpoints." || { echo "  [FAIL] Service 'falcon-service' has $EP_COUNT endpoints (expected 10)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 7 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 7 FAILED!"; exit 1; }
