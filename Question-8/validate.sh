#!/bin/bash
PASS=true
NS="app-team"

REP=$(kubectl get deployment web-frontend -n "$NS" -o jsonpath='{.spec.replicas}' 2>/dev/null)
[ "$REP" = "3" ] && echo "  [PASS] Deployment 'web-frontend' has 3 replicas." || { echo "  [FAIL] replicas='$REP' (expected 3)."; PASS=false; }

TIER=$(kubectl get deployment web-frontend -n "$NS" -o jsonpath='{.spec.template.metadata.labels.tier}' 2>/dev/null)
[ "$TIER" = "proxy" ] && echo "  [PASS] Pod template has label 'tier=proxy'." || { echo "  [FAIL] Pod template label tier='$TIER' (expected 'proxy')."; PASS=false; }

SVC_TYPE=$(kubectl get svc gateway -n "$NS" -o jsonpath='{.spec.type}' 2>/dev/null)
SVC_PORT=$(kubectl get svc gateway -n "$NS" -o jsonpath='{.spec.ports[0].port}' 2>/dev/null)
[ "$SVC_TYPE" = "NodePort" ] && [ "$SVC_PORT" = "81" ] && echo "  [PASS] Service 'gateway' is NodePort on port 81." || { echo "  [FAIL] Service type='$SVC_TYPE', port='$SVC_PORT' (expected NodePort/81)."; PASS=false; }

EP_COUNT=$(kubectl get endpoints gateway -n "$NS" -o jsonpath='{.subsets[0].addresses[*].ip}' 2>/dev/null | wc -w | tr -d ' ')
[ "$EP_COUNT" = "3" ] && echo "  [PASS] Service 'gateway' has 3 active endpoints." || { echo "  [FAIL] Service 'gateway' has $EP_COUNT endpoints (expected 3)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 8 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 8 FAILED!"; exit 1; }
