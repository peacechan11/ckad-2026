# Solution Notes: Question 12 - Move Hardcoded Secrets to a Secret

# Step 1: Inspect hardcoded environment variables on Deployment postgres-db
kubectl describe deployment postgres-db -n data-layer | grep -A6 "Environment"

# Step 2: Create Secret postgres-creds in namespace data-layer
kubectl create secret generic postgres-creds \
  --from-literal=username=admin \
  --from-literal=database=myappdb \
  --from-literal=password=S3cur3P@ss! \
  --namespace=data-layer

kubectl describe secret postgres-creds -n data-layer

# Step 3: Update Deployment postgres-db to reference postgres-creds (do NOT delete Deployment)
kubectl set env deployment/postgres-db -n data-layer \
  --from=secret/postgres-creds --prefix="" 2>/dev/null || true

# Or patch env vars explicitly to map POSTGRES_USER, POSTGRES_DB, POSTGRES_PASSWORD:
kubectl patch deployment postgres-db -n data-layer --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/env","value":[
    {"name":"POSTGRES_USER","valueFrom":{"secretKeyRef":{"name":"postgres-creds","key":"username"}}},
    {"name":"POSTGRES_DB","valueFrom":{"secretKeyRef":{"name":"postgres-creds","key":"database"}}},
    {"name":"POSTGRES_PASSWORD","valueFrom":{"secretKeyRef":{"name":"postgres-creds","key":"password"}}}
  ]}
]'

# Step 4: Verify rollout and secret references
kubectl rollout status deployment/postgres-db -n data-layer
kubectl describe deployment postgres-db -n data-layer | grep -A15 "Environment"
