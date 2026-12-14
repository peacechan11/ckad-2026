# Question 13: Fix LimitRange Memory Violation

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Task:
#
# Pods of the Deployment cache-db in the namespace ironclad fail to start because their containers have exhausted resources. Update the cache-db Deployment so the Pods:
#
# - Request 15Mi of memory for their containers
# - Set the memory limit to half of the maximum memory capacity configured for the ironclad namespace
#
# The configuration manifest for the cache-db Deployment can be found at /ckad/ironclad-ops/cache-db.yaml
