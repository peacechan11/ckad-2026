# Solution Notes: Question 5 - Debug Service & Ingress Misconfiguration

# Step 1: Inspect manifests in $HOME/ckad/app-routing/
cat "$HOME/ckad/app-routing/deployment.yaml"
cat "$HOME/ckad/app-routing/service.yaml"
cat "$HOME/ckad/app-routing/ingress.yaml"

# Step 2: Fix service.yaml (selector: app: web-server, targetPort: 80)
cat <<EOF > "$HOME/ckad/app-routing/service.yaml"
apiVersion: v1
kind: Service
metadata:
  name: web-server-svc
  namespace: app-routing
spec:
  selector:
    app: web-server
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
EOF

# Step 3: Fix ingress.yaml (backend service name: web-server-svc)
cat <<EOF > "$HOME/ckad/app-routing/ingress.yaml"
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web-ingress
  namespace: app-routing
spec:
  ingressClassName: traefik
  rules:
  - host: web-app.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-server-svc
            port:
              number: 80
EOF

# Step 4: Apply fixes and verify
kubectl apply -f "$HOME/ckad/app-routing/service.yaml"
kubectl apply -f "$HOME/ckad/app-routing/ingress.yaml"
kubectl get endpoints web-server-svc -n app-routing
curl -L http://web-app.local
