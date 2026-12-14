#!/bin/bash
PASS=true
TAR_PATH="/ckad/app-build/webapp-2.1.tar"

if [ -f "$TAR_PATH" ]; then
    echo "  [PASS] Exported archive exists at '$TAR_PATH'."
else
    echo "  [FAIL] Archive '$TAR_PATH' not found."
    exit 1
fi

if [ -s "$TAR_PATH" ]; then
    echo "  [PASS] Archive is non-empty ($(du -h "$TAR_PATH" | awk '{print $1}'))."
else
    echo "  [FAIL] Archive '$TAR_PATH' is empty."
    PASS=false
fi

if tar -tf "$TAR_PATH" 2>/dev/null | grep -q "oci-layout"; then
    echo "  [PASS] Archive contains 'oci-layout' (valid OCI archive format)."
else
    echo "  [FAIL] Archive missing 'oci-layout' (expected OCI archive format)."
    PASS=false
fi

if tar -tf "$TAR_PATH" 2>/dev/null | grep -q "index.json"; then
    echo "  [PASS] Archive contains 'index.json'."
else
    echo "  [FAIL] Archive missing 'index.json'."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 14 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 14 FAILED!"; exit 1; }
