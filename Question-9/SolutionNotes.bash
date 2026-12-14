# Solution Notes: Question 9 - Fix Deprecated API & Deploy

# Step 1: Inspect legacy manifest
cat "$HOME/ckad/legacy-app/app.yaml"

# Step 2: Update apiVersion to apps/v1 and add mandatory spec.selector.matchLabels
cat <<EOF > "$HOME/ckad/legacy-app/app.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-web
  namespace: sandstone
spec:
  replicas: 2
  selector:
    matchLabels:
      app: legacy-web
  template:
    metadata:
      labels:
        app: legacy-web
    spec:
      containers:
      - name: legacy-web
        image: devopstechtales/ckad-exam-questions:1.15.7
        command:
        - sh
        - -c
        - while true; do echo 'Legacy App Running'; sleep 10; done
        ports:
        - containerPort: 80
EOF

# Step 3: Deploy the updated manifest
kubectl apply -f "$HOME/ckad/legacy-app/app.yaml"

# Step 4: Verify deployment
kubectl get deployment legacy-web -n sandstone
kubectl get pods -n sandstone
