# Question 5: Debug Service & Ingress Misconfiguration

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Task:
#
# In the namespace app-routing, the Deployment web-server is exposed via the Ingress web-ingress. The manifest files for the Deployment, Service, and Ingress can be found in the directory /ckad/app-routing/.
#
# The Deployment should be accessible, but it currently returns an error.
#
# Identify and fix the issue by updating the relevant resources so the Deployment can be accessed as intended.
#
# Note: The Deployment is correct — do NOT modify it. Assume the Deployment is functional.
#
# Finally, test access using:
# bash
# curl -L http://web-app.local
