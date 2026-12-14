#!/bin/bash
# ============================================================
# CKAD Practice | Q14: Build & Export Image in OCI Format
# setup_q14_problem_scenario.sh
# Writes Dockerfile only — no image built, no tar exported yet
# Run on: controlplane node (or wherever docker/podman/buildah lives)
# ============================================================

set -euo pipefail

BUILD_DIR="/ckad/app-build"
IMAGE_NAME="webapp"
IMAGE_TAG="2.1"
TAR_FILE="$BUILD_DIR/webapp-2.1.tar"

echo ""
echo "==========================================="
echo " CKAD Q14 — Setting up Image Build scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution produces:
# - the built webapp:2.1 image (in whichever tool's local store)
# - the exported webapp-2.1.tar file
# The Dockerfile itself is rewritten fresh in Step 2 regardless.
echo "[0/2] Reverting any previous solution changes..."

if command -v docker &>/dev/null; then
  docker rmi "${IMAGE_NAME}:${IMAGE_TAG}" &>/dev/null || true
fi
if command -v podman &>/dev/null; then
  podman rmi "${IMAGE_NAME}:${IMAGE_TAG}" &>/dev/null || true
fi
if command -v buildah &>/dev/null; then
  buildah rmi "${IMAGE_NAME}:${IMAGE_TAG}" &>/dev/null || true
fi

rm -f "$TAR_FILE"
echo "  Reverted (built image and tar file removed, if present)."

# ── Step 1: Create directory ────────────────────────────────────
echo "[1/2] Ensuring build directory exists..."
sudo mkdir -p "$BUILD_DIR"
sudo chown "$(id -u):$(id -g)" "$BUILD_DIR"
echo "  Directory ready."

# ── Step 2: Write the Dockerfile ─────────────────────────────────
echo "[2/2] Writing Dockerfile..."

cat <<EOF > "$BUILD_DIR/Dockerfile"
FROM ubuntu:20.04
LABEL maintainer="devopstechtales"
RUN apt-get update && \\
    apt-get install -y curl wget && \\
    apt-get clean
WORKDIR /app
COPY . .
RUN echo "webapp v2.1" > /app/version.txt
CMD ["cat", "/app/version.txt"]
EOF

echo "  Dockerfile written."
cat "$BUILD_DIR/Dockerfile"

echo ""
echo "✅ Q14 scenario is ready!"
echo ""
echo "   Dockerfile at: $BUILD_DIR/Dockerfile"
echo "   No image built, no tar exported yet."
echo "   Now go build it! 💪"
echo ""
