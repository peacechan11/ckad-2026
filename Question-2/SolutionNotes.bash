# Solution Notes: Question 2 - NetworkPolicy (Pod Label Access)

# Step 1: List existing NetworkPolicies
kubectl get networkpolicy -n netpol-lab

# Step 2: Describe NetworkPolicies to find required labels
kubectl describe networkpolicy access-frontend -n netpol-lab
kubectl describe networkpolicy access-datastore -n netpol-lab

# Step 3: Add required labels to app-connector (do NOT modify NetworkPolicies)
kubectl label pod app-connector -n netpol-lab frontend-access=true
kubectl label pod app-connector -n netpol-lab datastore-access=true

# Step 4: Verify labels applied
kubectl get pod app-connector -n netpol-lab --show-labels
