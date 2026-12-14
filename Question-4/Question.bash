# Question 4: CronJob - DNS Checker

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task.
#
# Task:
#
# 1. Create a CronJob named dns-checker that runs a Pod with a single container:
#    - Container name: dns-check
#    - Image: busybox
#    - Command: ["sh", "-c", "grep -i nameserver /etc/resolv.conf"]
#    - Configure the CronJob with:
#      - Run every 30 minutes
#      - Retain 96 completed Jobs
#      - Retain 196 failed Jobs
#      - Never restart the Pod
#      - Terminate the Pod after 8 seconds
#
# 2. For testing purposes, manually create and run a Job named dns-checker-test from the CronJob dns-checker
