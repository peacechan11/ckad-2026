# Question 1: Ingress - Path Rewrite

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task.
#
# Task:
#
# A web application is running in the namespace external. An nginx-based application is deployed and exposed via a Service nginx-service on port 8080.
#
# Create an Ingress resource named external-ingress to expose the application externally using the URL external.sterling-web.local.
#
# Note: The application must be accessible at the path /web-portal and should return a valid response when tested with:
#
# bash
# curl -L http://external.sterling-web.local/web-portal
