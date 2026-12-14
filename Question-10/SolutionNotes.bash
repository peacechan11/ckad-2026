# Solution Notes: Question 10 - Add Readiness Probe

# Step 1: Patch or edit Deployment web-probe in namespace staging-ops to add readinessProbe
kubectl patch deployment web-probe -n staging-ops --type=json -p='[
  {
    "op": "add",
    "path": "/spec/template/spec/containers/0/readinessProbe",
    "value": {
      "httpGet": {"path": "/healthz/return200", "port": 80},
      "initialDelaySeconds": 15,
      "periodSeconds": 20
    }
  }
]'

# Step 2: Verify rollout and readiness probe
kubectl rollout status deployment/web-probe -n staging-ops
kubectl describe deployment web-probe -n staging-ops | grep -A8 "Readiness"
kubectl get pods -n staging-ops
