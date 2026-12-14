# Solution Notes: Question 1 - Ingress (Path Rewrite)

# Option A: Using Traefik Ingress Controller (installed by LabSetUp.bash)
# Step 1: Create Traefik Middleware for path rewrite
cat <<EOF | kubectl apply -f -
apiVersion: traefik.io/v1alpha1
kind: Middleware
metadata:
  name: strip-prefix
  namespace: external
spec:
  stripPrefix:
    prefixes:
      - /web-portal
EOF

kubectl get middleware -n external

# Step 2: Create Ingress with middleware annotation
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: external-ingress
  namespace: external
  annotations:
    traefik.ingress.kubernetes.io/router.middlewares: external-strip-prefix@kubernetescrd
spec:
  ingressClassName: traefik
  rules:
  - host: external.sterling-web.local
    http:
      paths:
      - path: /web-portal
        pathType: Prefix
        backend:
          service:
            name: nginx-service
            port:
              number: 8080
EOF

# Step 3: Verify Ingress and test with curl
kubectl get ingress -n external
kubectl describe ingress external-ingress -n external
curl -L http://external.sterling-web.local/web-portal

# Option B: Using Nginx Ingress Controller (if nginx ingress controller is used)
# cat <<EOF | kubectl apply -f -
# apiVersion: networking.k8s.io/v1
# kind: Ingress
# metadata:
#   name: external-ingress
#   namespace: external
#   annotations:
#     nginx.ingress.kubernetes.io/rewrite-target: /
# spec:
#   ingressClassName: nginx
#   rules:
#   - host: external.sterling-web.local
#     http:
#       paths:
#       - path: /web-portal
#         pathType: Prefix
#         backend:
#           service:
#             name: nginx-service
#             port:
#               number: 8080
# EOF
