# Solution Notes: Question 14 - Build & Export Image in OCI Format

# Step 1: Check Dockerfile
cat /ckad/app-build/Dockerfile

# Step 2: Build and export in OCI format (using podman, buildah, or docker+skopeo)
# Option A: Podman (recommended for pure OCI archive)
podman build -t webapp:2.1 /ckad/app-build/
podman save --format oci-archive -o /ckad/app-build/webapp-2.1.tar webapp:2.1

# Option B: Buildah
# buildah bud -t webapp:2.1 /ckad/app-build/
# buildah push webapp:2.1 oci-archive:/ckad/app-build/webapp-2.1.tar

# Option C: Docker + Skopeo
# docker build -t webapp:2.1 /ckad/app-build/
# skopeo copy docker-daemon:webapp:2.1 oci-archive:/ckad/app-build/webapp-2.1.tar

# Step 3: Verify OCI archive
ls -lh /ckad/app-build/webapp-2.1.tar
tar -tf /ckad/app-build/webapp-2.1.tar | head -10
