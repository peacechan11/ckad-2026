# Question 12: Move Hardcoded Secrets to a Secret

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Context:
# You need to move hardcoded secrets in a Pod's environment variables to a Kubernetes Secret and use the Secret in the Pod.
#
# Task:
#
# 1. Create a new Secret named postgres-creds in the namespace data-layer. It must contain the three secret values currently hardcoded in the environment variables of the Pods from the Deployment postgres-db running in the namespace data-layer. Use the following keys:
#    - username
#    - database
#    - password
#
# 2. Modify the Deployment postgres-db to use the new Secret. Set the environment variables so their values are taken from the username, database, and password keys of the new Secret.
#
#    > Do NOT delete the existing Deployment, as this will result in a lower score.
