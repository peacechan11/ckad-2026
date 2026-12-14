# Solution Notes: Question 15 - Resource Requests, Limits & ResourceQuota

# Step 1: Check existing ResourceQuota in namespace pod-resources
kubectl describe ns pod-resources

# Step 2: Update Deployment nginx-resources (requests: 30m/38Mi, limits: 60m/76Mi)
kubectl patch deployment nginx-resources -n pod-resources --type=json -p='[
  {
    "op": "replace",
    "path": "/spec/template/spec/containers/0/resources",
    "value": {
      "requests": {"cpu": "30m", "memory": "38Mi"},
      "limits":   {"cpu": "60m", "memory": "76Mi"}
    }
  }
]'

# Step 3: Update ResourceQuota pod-resources-quota to match total pod limits (60m CPU, 76Mi memory)
kubectl patch resourcequota pod-resources-quota -n pod-resources \
  --type=merge -p '{"spec":{"hard":{"limits.cpu":"60m","limits.memory":"76Mi"}}}'

# Step 4: Verify deployment and ResourceQuota
kubectl rollout status deployment/nginx-resources -n pod-resources
kubectl describe ns pod-resources
