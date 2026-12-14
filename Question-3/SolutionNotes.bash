# Solution Notes: Question 3 - RBAC (ServiceAccount & Role Binding)

# Step 1: Check deployment logs to identify required permission
kubectl logs -n cute-panda deploy/scraper

# Step 2: Create new ServiceAccount
kubectl create serviceaccount scraper -n cute-panda
kubectl get serviceaccount -n cute-panda

# Step 3: List and inspect existing Roles to find the most appropriate one
kubectl get roles -n cute-panda
kubectl describe role event-reader -n cute-panda
kubectl describe role pod-logs -n cute-panda
kubectl describe role pod-list -n cute-panda

# Step 4: Bind pod-list Role to scraper ServiceAccount
kubectl create rolebinding scraper-binding \
  --role=pod-list \
  --serviceaccount=cute-panda:scraper \
  --namespace=cute-panda

# Step 5: Update Deployment to use new ServiceAccount
kubectl set serviceaccount deployment/scraper scraper -n cute-panda

# Step 6: Verify rollout and logs
kubectl rollout status deployment/scraper -n cute-panda
kubectl logs -n cute-panda deploy/scraper
