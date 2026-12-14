# Solution Notes: Question 4 - CronJob (DNS Checker)

# Step 1: Create the CronJob
cat <<EOF | kubectl apply -f -
apiVersion: batch/v1
kind: CronJob
metadata:
  name: dns-checker
  namespace: cron-ops
spec:
  schedule: "*/30 * * * *"
  successfulJobsHistoryLimit: 96
  failedJobsHistoryLimit: 196
  jobTemplate:
    spec:
      activeDeadlineSeconds: 8
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: dns-check
            image: busybox
            command:
            - sh
            - -c
            - grep -i nameserver /etc/resolv.conf
EOF

# Step 2: Verify CronJob created
kubectl get cronjob dns-checker -n cron-ops
kubectl describe cronjob dns-checker -n cron-ops

# Step 3: Manually trigger a Job from CronJob for testing
kubectl create job dns-checker-test \
  --from=cronjob/dns-checker \
  --namespace=cron-ops

# Step 4: Verify Job created and check logs
kubectl get job dns-checker-test -n cron-ops
kubectl logs -n cron-ops -l job-name=dns-checker-test
