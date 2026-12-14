# Question 10: Add Readiness Probe

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Task:
#
# A Deployment named web-probe in the namespace staging-ops runs a web application on port 80. Modify the Deployment to add a readiness probe with the following configuration:
#
# - Path: /healthz/return200
# - initialDelaySeconds: 15
# - periodSeconds: 20
