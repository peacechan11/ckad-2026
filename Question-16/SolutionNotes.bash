# Solution Notes: Question 16 - Container SecurityContext

# Step 1: Inspect manifest at /ckad/secure-zone-ops/api-broker.yaml
cat /ckad/secure-zone-ops/api-broker.yaml

# Step 2: Update manifest with container-level securityContext
cat <<EOF > /ckad/secure-zone-ops/api-broker.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-broker
  namespace: secure-zone
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api-broker
  template:
    metadata:
      labels:
        app: api-broker
    spec:
      containers:
      - name: api-broker
        image: devopstechtales/ckad-exam-questions:1.12.7
        command:
        - sh
        - -c
        - while true; do echo 'Broker Running'; sleep 10; done
        securityContext:
          runAsUser: 30000
          allowPrivilegeEscalation: false
          capabilities:
            add:
            - NET_BIND_SERVICE
EOF

# Step 3: Apply and verify
kubectl apply -f /ckad/secure-zone-ops/api-broker.yaml
kubectl rollout status deployment/api-broker -n secure-zone
kubectl describe deployment api-broker -n secure-zone | grep -A10 "Security"
kubectl exec -n secure-zone deploy/api-broker -- id
