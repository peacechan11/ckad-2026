#!/bin/bash
PASS=true
NS="cron-ops"
CJ="dns-checker"

if kubectl get cronjob "$CJ" -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] CronJob '$CJ' exists in namespace '$NS'."
else
    echo "  [FAIL] CronJob '$CJ' not found in namespace '$NS'."
    exit 1
fi

SCHED=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.schedule}')
[ "$SCHED" = "*/30 * * * *" ] && echo "  [PASS] Schedule is '*/30 * * * *'." || { echo "  [FAIL] Schedule='$SCHED' (expected '*/30 * * * *')."; PASS=false; }

SUCC=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.successfulJobsHistoryLimit}')
[ "$SUCC" = "96" ] && echo "  [PASS] successfulJobsHistoryLimit=96." || { echo "  [FAIL] successfulJobsHistoryLimit='$SUCC' (expected 96)."; PASS=false; }

FAIL=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.failedJobsHistoryLimit}')
[ "$FAIL" = "196" ] && echo "  [PASS] failedJobsHistoryLimit=196." || { echo "  [FAIL] failedJobsHistoryLimit='$FAIL' (expected 196)."; PASS=false; }

ADL=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.jobTemplate.spec.activeDeadlineSeconds}')
[ "$ADL" = "8" ] && echo "  [PASS] activeDeadlineSeconds=8." || { echo "  [FAIL] activeDeadlineSeconds='$ADL' (expected 8)."; PASS=false; }

RP=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.jobTemplate.spec.template.spec.restartPolicy}')
[ "$RP" = "Never" ] && echo "  [PASS] restartPolicy=Never." || { echo "  [FAIL] restartPolicy='$RP' (expected 'Never')."; PASS=false; }

CNAME=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.jobTemplate.spec.template.spec.containers[0].name}')
CIMG=$(kubectl get cronjob "$CJ" -n "$NS" -o jsonpath='{.spec.jobTemplate.spec.template.spec.containers[0].image}')
[ "$CNAME" = "dns-check" ] && [[ "$CIMG" == busybox* ]] && echo "  [PASS] Container '$CNAME' uses image '$CIMG'." || { echo "  [FAIL] Container='$CNAME', Image='$CIMG'."; PASS=false; }

if kubectl get job dns-checker-test -n "$NS" >/dev/null 2>&1; then
    echo "  [PASS] Manual Job 'dns-checker-test' exists."
else
    echo "  [FAIL] Manual Job 'dns-checker-test' not found in '$NS'."
    PASS=false
fi

[ "$PASS" = true ] && { echo "✅ [SUCCESS] Question 4 PASSED!"; exit 0; } || { echo "❌ [FAILURE] Question 4 FAILED!"; exit 1; }
