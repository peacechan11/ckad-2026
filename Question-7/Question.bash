# Question 7: Canary Deployment

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Context:
# To test a new application release, you need to prepare a canary deployment strategy.
#
# Task:
#
# The Service falcon-service in the namespace swift-birds points to 5 Pods created by the Deployment stable-falcon-deployment. The manifest file for stable-falcon-deployment can be found at /ckad/swift-birds/.
#
# 1. Create an identical Deployment in the same namespace, named canary-falcon-deployment.
# 2. Modify both Deployments so that:
#    - The maximum total number of Pods running in the namespace swift-birds is 10
#    - 40% of traffic to falcon-service is routed to the Pods of canary-falcon-deployment
