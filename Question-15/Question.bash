# Question 15: Resource Requests, Limits & ResourceQuota

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Context:
# You need to create a Pod that requests specific amounts of CPU and memory.
#
# Task:
#
# Modify the Pods of the Deployment nginx-resources in the namespace pod-resources to:
#
# - Request 30m CPU and 38Mi memory
# - Set CPU and memory limits to twice their respective requests
# - Ensure the maximum total resources available to the Pods of Deployment nginx-resources match the total resources in the namespace
