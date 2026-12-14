#!/bin/bash
PASS=true
NS="data-layer"
SEC="postgres-creds"
DEP="postgres-db"

if kubectl get secret "$SEC" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Secret '$SEC' exists in namespace '$NS'."
else
    echo "  [FAIL] Secret '$SEC' not found in namespace '$NS'."
    exit 1
fi

for key in username database password; do
    VAL=$(kubectl get secret "$SEC" -n "$NS" -o jsonpath="{.data.${key}}" | base64 -d 2>/dev/null)
    [ -n "$VAL" ] && echo "  [PASS] Secret key '$key' is populated." || { echo "  [FAIL] Secret key '$key' is missing or empty."; PASS=false; }
done

ENV_JSON=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].env}' 2>/dev/null)
for ref in '"key":"username"' '"key":"database"' '"key":"password"'; do
    if echo "$ENV_JSON" | grep -q "$ref"; then
        echo "  [PASS] Deployment '$DEP' references secret key $ref."
    else
        echo "  [FAIL] Deployment '$DEP' missing secretKeyRef for $ref."
        PASS=false
    fi
done

if echo "$ENV_JSON" | grep -q '"name":"postgres-creds"'; then
    echo "  [PASS] Deployment '$DEP' references Secret 'postgres-creds'."
else
    echo "  [FAIL] Deployment '$DEP' does not reference Secret 'postgres-creds'."
    PASS=false
fi

READY=$(kubectl get deployment "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}')
[ "${READY:-0}" -ge 1 ] && echo "  [PASS] Deployment '$DEP' is ready." || { echo "  [FAIL] Deployment '$DEP' is not ready."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 12 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 12 FAILED!"; exit 1; }
