#!/bin/bash
# ============================================================
# CKAD Practice | Q04: CronJob - DNS Checker
# setup_q04_problem_scenario.sh
# Creates cron-ops namespace only — CronJob built from scratch
# Run on: controlplane node
# ============================================================

set -euo pipefail

NAMESPACE="cron-ops"

echo ""
echo "==========================================="
echo " CKAD Q04 — Setting up CronJob scenario..."
echo "==========================================="
echo ""

# ── Step 0: Revert solution-specific changes (fast) ────────────
# Only undoes what THIS question's solution creates:
# - CronJob dns-checker
# - Job dns-checker-test, plus any Jobs the CronJob's own
#   schedule may have spawned (this namespace only ever holds
#   CronJob-related jobs, so a full jobs wipe is safe here).
echo "[0/2] Reverting any previous solution changes..."
kubectl delete cronjob dns-checker -n "$NAMESPACE" --ignore-not-found
kubectl delete jobs --all -n "$NAMESPACE" --ignore-not-found
echo "  Reverted."

# ── Step 1: Create the namespace ───────────────────────────────
echo "[1/2] Ensuring namespace '$NAMESPACE' exists..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
echo "  Namespace ready."

# ── Step 2: Verify ────────────────────────────────────────────────
echo "[2/2] Verifying namespace..."
kubectl get namespace "$NAMESPACE"
kubectl get cronjob,job,pods -n "$NAMESPACE"

echo ""
echo "✅ Q04 scenario is ready!"
echo ""
echo "   No CronJob or Job exists yet."
echo "   Now go create dns-checker! 💪"
echo ""
