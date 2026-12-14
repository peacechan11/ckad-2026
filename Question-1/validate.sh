#!/bin/bash
PASS=true
NS="external"
ING="external-ingress"

if kubectl get ingress "$ING" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Ingress '$ING' exists in namespace '$NS'."
else
    echo "  [FAIL] Ingress '$ING' not found in namespace '$NS'."
    exit 1
fi

HOST=$(kubectl get ingress "$ING" -n "$NS" -o jsonpath='{.spec.rules[0].host}')
[ "$HOST" = "external.sterling-web.local" ] && echo "  [PASS] Host is 'external.sterling-web.local'." || { echo "  [FAIL] Host='$HOST' (expected 'external.sterling-web.local')."; PASS=false; }

PATH_VAL=$(kubectl get ingress "$ING" -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].path}')
[ "$PATH_VAL" = "/web-portal" ] && echo "  [PASS] Path is '/web-portal'." || { echo "  [FAIL] Path='$PATH_VAL' (expected '/web-portal')."; PASS=false; }

SVC_NAME=$(kubectl get ingress "$ING" -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}')
SVC_PORT=$(kubectl get ingress "$ING" -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}')
[ "$SVC_NAME" = "nginx-service" ] && [ "$SVC_PORT" = "8080" ] && echo "  [PASS] Backend is 'nginx-service:8080'." || { echo "  [FAIL] Backend='$SVC_NAME:$SVC_PORT' (expected 'nginx-service:8080')."; PASS=false; }

HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' -L http://external.sterling-web.local/web-portal || true)
[ "$HTTP_CODE" = "200" ] && echo "  [PASS] HTTP GET http://external.sterling-web.local/web-portal returned 200." || { echo "  [FAIL] HTTP GET returned '$HTTP_CODE' (expected 200)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 1 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 1 FAILED!"; exit 1; }
