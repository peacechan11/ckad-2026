# Solution Notes: Question 11 - RBAC (Find Correct ServiceAccount)

# Step 1: Check deployment logs to identify Forbidden error
kubectl logs -n falcon deploy/eagle-deployment

# Step 2: Inspect ServiceAccounts, RoleBindings, and Roles in namespace falcon
kubectl get serviceaccounts -n falcon
kubectl get rolebindings -n falcon
kubectl describe rolebinding falcon-rolebinding -n falcon
kubectl describe rolebinding web-rolebinding -n falcon
kubectl describe role falcon-role -n falcon
kubectl describe role web-role -n falcon
# falcon-role has 'list' on serviceaccounts and is bound to falcon-sa

# Step 3: Update /ckad/falcon-ops/eagle-deployment.yaml to set serviceAccountName: falcon-sa
# (or apply via kubectl set serviceaccount / manifest edit)
kubectl set serviceaccount deployment/eagle-deployment falcon-sa -n falcon

# Step 4: Verify rollout and logs
kubectl rollout status deployment/eagle-deployment -n falcon
kubectl logs -n falcon deploy/eagle-deployment
