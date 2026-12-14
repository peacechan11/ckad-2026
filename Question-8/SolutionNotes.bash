# Solution Notes: Question 8 - Scale, Label & Expose Deployment

# Step 1: Scale Deployment to 3 replicas
kubectl scale deployment web-frontend --replicas=3 -n app-team
kubectl get deployment web-frontend -n app-team

# Step 2: Add label tier=proxy to Pod template
kubectl patch deployment web-frontend -n app-team \
  --type=json \
  -p='[{"op":"add","path":"/spec/template/metadata/labels/tier","value":"proxy"}]'

kubectl get pods -n app-team --show-labels

# Step 3: Create NodePort Service named gateway on TCP port 81
kubectl expose deployment web-frontend \
  --name=gateway \
  --type=NodePort \
  --port=81 \
  --target-port=81 \
  --namespace=app-team

# Step 4: Verify Service and Endpoints
kubectl get svc gateway -n app-team
kubectl get endpoints gateway -n app-team
