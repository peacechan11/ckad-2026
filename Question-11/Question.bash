# Question 11: RBAC - Find Correct ServiceAccount

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Context:
# A Pod from the Deployment eagle-deployment in the namespace falcon is logging errors.
#
# Task:
#
# 1. View the logs to identify the error message. The error will include:
#
#    User "system:serviceaccount:falcon:default" cannot list resource
#    "serviceaccounts" in API group "" in the namespace "falcon"
#
#
# 2. Update the Deployment eagle-deployment to resolve the error in the Pod logs.
#    > The manifest file for eagle-deployment can be found at /ckad/falcon-ops/eagle-deployment.yaml
