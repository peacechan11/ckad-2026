# Solution Notes: Question 13 - Fix LimitRange Memory Violation

# Step 1: Check namespace LimitRange (max memory = 60Mi -> half = 30Mi)
kubectl describe ns ironclad

# Step 2: Inspect manifest at $HOME/ckad/ironclad-ops/cache-db.yaml
cat "$HOME/ckad/ironclad-ops/cache-db.yaml"

# Step 3: Update memory request to 15Mi and limit to 30Mi
sed -i 's/memory: "50Mi"/memory: "15Mi"/' "$HOME/ckad/ironclad-ops/cache-db.yaml"
sed -i 's/memory: "80Mi"/memory: "30Mi"/' "$HOME/ckad/ironclad-ops/cache-db.yaml"

# Step 4: Apply and verify
kubectl apply -f "$HOME/ckad/ironclad-ops/cache-db.yaml"
kubectl rollout status deployment/cache-db -n ironclad
kubectl get pods -n ironclad
kubectl describe pod -n ironclad | grep -A6 "Limits"
