# Solution Notes: Question 17 - Modify Container Name & Image on Paused Deployment

# Step 1: Update container name to 'core', image to 'devopstechtales/ckad-exam-questions:core', and unpause
kubectl patch deployment alpine-runner -n rapid-fire --type=json -p='[
  {"op": "replace", "path": "/spec/template/spec/containers/0/name", "value": "core"},
  {"op": "replace", "path": "/spec/template/spec/containers/0/image", "value": "devopstechtales/ckad-exam-questions:core"},
  {"op": "replace", "path": "/spec/paused", "value": false}
]'

# Step 2: Verify rollout completed and changes applied
kubectl rollout status deployment/alpine-runner -n rapid-fire
kubectl get deployment alpine-runner -n rapid-fire -o jsonpath='{.spec.template.spec.containers[*].name}{" "}{.spec.template.spec.containers[*].image}{"\n"}'
