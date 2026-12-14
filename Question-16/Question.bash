# Question 16: Container SecurityContext

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Task:
#
# Modify the existing Deployment api-broker running in the namespace secure-zone so that its container:
#
# - Runs as user 30000
# - Disables privilege escalation
# - Adds the NET_BIND_SERVICE capability
#
# The manifest file for api-broker can be found at /ckad/secure-zone-ops/api-broker.yaml
