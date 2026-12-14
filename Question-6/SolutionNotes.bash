# Solution Notes: Question 6 - Upgrade and Rollback

# Task 1: Update the rolling update strategy (maxSurge: 5%, maxUnavailable: 5%)
kubectl patch deployment nginx-frontend -n webteam \
  -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":"5%","maxUnavailable":"5%"}}}}'

kubectl describe deployment nginx-frontend -n webteam | grep -A3 "RollingUpdateStrategy"

# Task 2: Update the image to devopstechtales/ckad-exam-questions:1.15.7
kubectl set image deployment/nginx-frontend \
  ckad-exam-questions=devopstechtales/ckad-exam-questions:1.15.7 \
  -n webteam \
  --record

kubectl rollout status deployment/nginx-frontend -n webteam
kubectl rollout history deployment/nginx-frontend -n webteam

# Task 3: Roll back to the previous version
kubectl rollout undo deployment/nginx-frontend -n webteam
kubectl rollout status deployment/nginx-frontend -n webteam
kubectl describe deployment nginx-frontend -n webteam | grep Image
