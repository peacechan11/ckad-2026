#!/bin/bash
PASS=true
NS="app-routing"

SEL=$(kubectl get svc web-server-svc -n "$NS" -o jsonpath='{.spec.selector.app}' 2>/dev/null)
[ "$SEL" = "web-server" ] && echo "  [PASS] Service selector app='web-server'." || { echo "  [FAIL] Service selector app='$SEL' (expected 'web-server')."; PASS=false; }

TP=$(kubectl get svc web-server-svc -n "$NS" -o jsonpath='{.spec.ports[0].targetPort}' 2>/dev/null)
[ "$TP" = "80" ] && echo "  [PASS] Service targetPort=80." || { echo "  [FAIL] Service targetPort='$TP' (expected 80)."; PASS=false; }

EP=$(kubectl get endpoints web-server-svc -n "$NS" -o jsonpath='{.subsets[0].addresses[0].ip}' 2>/dev/null)
[ -n "$EP" ] && echo "  [PASS] Service 'web-server-svc' has active endpoints ($EP)." || { echo "  [FAIL] Service 'web-server-svc' has no endpoints."; PASS=false; }

ING_SVC=$(kubectl get ingress web-ingress -n "$NS" -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}' 2>/dev/null)
[ "$ING_SVC" = "web-server-svc" ] && echo "  [PASS] Ingress backend points to 'web-server-svc'." || { echo "  [FAIL] Ingress backend='$ING_SVC' (expected 'web-server-svc')."; PASS=false; }

HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' -L http://web-app.local || true)
[ "$HTTP_CODE" = "200" ] && echo "  [PASS] HTTP GET http://web-app.local returned 200." || { echo "  [FAIL] HTTP GET returned '$HTTP_CODE' (expected 200)."; PASS=false; }

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 5 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 5 FAILED!"; exit 1; }
