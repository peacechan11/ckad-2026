# Question 3: RBAC - ServiceAccount & Role Binding

# A Kubernetes cluster is already configured. You must connect to the correct context before attempting the task; failure to do so may result in a score of 0.
#
# Context:
# A Deployment requires specific RBAC permissions to function correctly.
#
# Task:
#
# 1. Identify the RBAC permissions required by the Deployment scraper running in the namespace cute-panda.
#
# 2. Create a new ServiceAccount named scraper in the namespace cute-panda.
#
# 3. Check the existing Roles in the namespace cute-panda and bind the most appropriate Role to the new ServiceAccount scraper.
#
# 4. Update the Deployment scraper to use the new ServiceAccount scraper.
