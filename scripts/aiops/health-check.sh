#!/bin/bash
# health-check.sh - Fallback health check script when AI tools unavailable
# Part of AIOps Troubleshooting (Chunk E) - Phase IV Constitution
#
# Usage: ./health-check.sh [namespace]
# Default namespace: todo-app

set -e

NAMESPACE=${1:-todo-app}

echo "=============================================="
echo "  KUBERNETES HEALTH CHECK: $NAMESPACE"
echo "  Generated: $(date)"
echo "  Tool: health-check.sh (kubectl-ai fallback)"
echo "=============================================="

echo ""
echo "## 1. POD STATUS"
echo "----------------------------------------"
kubectl get pods -n "$NAMESPACE" -o wide 2>/dev/null || echo "ERROR: Cannot get pods. Check namespace exists."

echo ""
echo "## 2. DEPLOYMENT STATUS"
echo "----------------------------------------"
kubectl get deployments -n "$NAMESPACE" 2>/dev/null || echo "ERROR: Cannot get deployments."

echo ""
echo "## 3. SERVICE STATUS"
echo "----------------------------------------"
kubectl get svc -n "$NAMESPACE" 2>/dev/null || echo "ERROR: Cannot get services."

echo ""
echo "## 4. RESOURCE USAGE"
echo "----------------------------------------"
kubectl top pods -n "$NAMESPACE" 2>/dev/null || echo "INFO: Metrics not available (metrics-server may not be running)"

echo ""
echo "## 5. POD RESTART COUNTS"
echo "----------------------------------------"
kubectl get pods -n "$NAMESPACE" -o jsonpath='{range .items[*]}{.metadata.name}{": restarts="}{.status.containerStatuses[0].restartCount}{"\n"}{end}' 2>/dev/null || echo "ERROR: Cannot get restart counts."

echo ""
echo "## 6. RECENT EVENTS (last 10)"
echo "----------------------------------------"
kubectl get events -n "$NAMESPACE" --sort-by='.lastTimestamp' 2>/dev/null | tail -10 || echo "ERROR: Cannot get events."

echo ""
echo "## 7. WARNINGS"
echo "----------------------------------------"
WARNING_COUNT=$(kubectl get events -n "$NAMESPACE" --field-selector type=Warning 2>/dev/null | wc -l)
if [ "$WARNING_COUNT" -gt 1 ]; then
    kubectl get events -n "$NAMESPACE" --field-selector type=Warning
else
    echo "No warnings found."
fi

echo ""
echo "## 8. PODS WITHOUT RESOURCE LIMITS"
echo "----------------------------------------"
# Check if jq is available, use fallback if not
if command -v jq &> /dev/null; then
    RESULT=$(kubectl get pods -n "$NAMESPACE" -o json 2>/dev/null | jq -r '
      .items[] |
      select(.spec.containers[].resources.limits == null) |
      "WARNING: Pod \(.metadata.name) missing resource limits"
    ' 2>/dev/null)
    if [ -n "$RESULT" ]; then
        echo "$RESULT"
    else
        echo "All pods have resource limits defined."
    fi
else
    # Fallback without jq
    for pod in $(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
        LIMITS=$(kubectl get pod "$pod" -n "$NAMESPACE" -o jsonpath='{.spec.containers[0].resources.limits}' 2>/dev/null)
        if [ -z "$LIMITS" ] || [ "$LIMITS" = "{}" ]; then
            echo "WARNING: Pod $pod missing resource limits"
        fi
    done
    echo "Resource limits check complete (jq not available, used fallback)."
fi

echo ""
echo "## 9. PROBE STATUS"
echo "----------------------------------------"
for pod in $(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
    echo "--- $pod ---"
    kubectl describe pod "$pod" -n "$NAMESPACE" 2>/dev/null | grep -A 2 -E "Readiness:|Liveness:" || echo "No probes configured"
done

echo ""
echo "## 10. ERROR STATES CHECK"
echo "----------------------------------------"
ERRORS=$(kubectl get pods -n "$NAMESPACE" 2>/dev/null | grep -E "CrashLoopBackOff|Pending|Error|ImagePullBackOff|OOMKilled" || true)
if [ -n "$ERRORS" ]; then
    echo "CRITICAL: Pods with errors detected:"
    echo "$ERRORS"
else
    echo "OK: No pods in error state."
fi

echo ""
echo "=============================================="
echo "  HEALTH CHECK COMPLETE"
echo "=============================================="
