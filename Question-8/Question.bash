# Question 8: Scale, Label & Expose Deployment

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Task:
#
# 1. Update the Deployment web-frontend in the namespace app-team:
#    - Scale it to run 3 Pod replicas
#    - Add the label tier: proxy to the Pods
#
# 2. Create a NodePort Service named gateway in the namespace app-team to expose the Deployment web-frontend on TCP port 81
