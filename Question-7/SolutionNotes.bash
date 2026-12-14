# Solution Notes: Question 7 - Canary Deployment

# Step 1: Check existing deployment manifest
cat "$HOME/ckad/swift-birds/stable-falcon-deployment.yaml"

# Step 2: Create canary deployment (40% of 10 = 4 replicas, same label app: falcon)
cp "$HOME/ckad/swift-birds/stable-falcon-deployment.yaml" \
   "$HOME/ckad/swift-birds/canary-falcon-deployment.yaml"

sed -i 's/name: stable-falcon-deployment/name: canary-falcon-deployment/' "$HOME/ckad/swift-birds/canary-falcon-deployment.yaml"
sed -i 's/replicas: 5/replicas: 4/' "$HOME/ckad/swift-birds/canary-falcon-deployment.yaml"

kubectl apply -f "$HOME/ckad/swift-birds/canary-falcon-deployment.yaml"

# Step 3: Scale stable deployment to 6 replicas (60% of 10)
kubectl scale deployment stable-falcon-deployment -n swift-birds --replicas=6

# Step 4: Verify deployments, pods, and endpoints
kubectl get deployment -n swift-birds
kubectl get pods -n swift-birds --show-labels
kubectl get endpoints falcon-service -n swift-birds
