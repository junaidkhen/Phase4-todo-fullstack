#!/bin/bash
# health-report.sh - Generate comprehensive namespace health report
# Part of AIOps Troubleshooting (Chunk E) - Phase IV Constitution
#
# Usage: ./health-report.sh [namespace] [--output FILE]
# Default namespace: todo-app
#
# This script simulates kagent-style health analysis using standard kubectl

set -e

NAMESPACE=${1:-todo-app}
OUTPUT_FILE=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        *)
            NAMESPACE="$1"
            shift
            ;;
    esac
done

generate_report() {
    echo "====================================="
    echo "  NAMESPACE HEALTH REPORT: $NAMESPACE"
    echo "  Generated: $(date)"
    echo "  Tool: health-report.sh (kagent fallback)"
    echo "====================================="

    echo -e "\n## 1. POD STATUS"
    kubectl get pods -n "$NAMESPACE" -o wide

    echo -e "\n## 2. DEPLOYMENT STATUS"
    kubectl get deployments -n "$NAMESPACE"

    echo -e "\n## 3. SERVICE STATUS"
    kubectl get svc -n "$NAMESPACE"

    echo -e "\n## 4. RESOURCE USAGE"
    kubectl top pods -n "$NAMESPACE" 2>/dev/null || echo "Metrics not available (enable metrics-server)"

    echo -e "\n## 5. RECENT EVENTS"
    kubectl get events -n "$NAMESPACE" --sort-by='.lastTimestamp' | tail -15

    echo -e "\n## 6. WARNINGS"
    kubectl get events -n "$NAMESPACE" --field-selector type=Warning 2>/dev/null || echo "No warnings"

    echo -e "\n## 7. PROBE STATUS"
    for pod in $(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}'); do
        echo "--- $pod ---"
        kubectl describe pod "$pod" -n "$NAMESPACE" | grep -A 3 -E "Readiness:|Liveness:" || echo "No probes"
    done

    echo -e "\n## 8. RESOURCE LIMITS CHECK"
    # Check if jq is available, use fallback if not
    if command -v jq &> /dev/null; then
        MISSING_LIMITS=$(kubectl get pods -n "$NAMESPACE" -o json | jq -r '
          .items[] |
          select(.spec.containers[].resources.limits == null) |
          "WARNING: \(.metadata.name) missing resource limits"
        ' 2>/dev/null)
        if [ -n "$MISSING_LIMITS" ]; then
            echo "$MISSING_LIMITS"
        else
            echo "OK: All pods have resource limits defined"
        fi
    else
        # Fallback without jq - check resources via jsonpath
        echo "Checking resource limits (jq not available, using jsonpath):"
        for pod in $(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}'); do
            LIMITS=$(kubectl get pod "$pod" -n "$NAMESPACE" -o jsonpath='{.spec.containers[0].resources.limits}' 2>/dev/null)
            if [ -z "$LIMITS" ] || [ "$LIMITS" = "{}" ]; then
                echo "WARNING: $pod missing resource limits"
            else
                echo "OK: $pod has limits: $LIMITS"
            fi
        done
    fi

    echo -e "\n## 9. SECRETS CHECK"
    echo "Secrets in namespace:"
    kubectl get secrets -n "$NAMESPACE" -o name

    echo -e "\n## 10. SUMMARY"
    TOTAL_PODS=$(kubectl get pods -n "$NAMESPACE" --no-headers 2>/dev/null | wc -l)
    RUNNING_PODS=$(kubectl get pods -n "$NAMESPACE" --no-headers 2>/dev/null | grep Running | wc -l)
    ERROR_PODS=$(kubectl get pods -n "$NAMESPACE" --no-headers 2>/dev/null | grep -E "CrashLoopBackOff|Pending|Error|ImagePullBackOff" | wc -l)

    echo "- Total Pods: $TOTAL_PODS"
    echo "- Running: $RUNNING_PODS"
    echo "- Error States: $ERROR_PODS"

    if [ "$RUNNING_PODS" -eq "$TOTAL_PODS" ] && [ "$ERROR_PODS" -eq 0 ]; then
        echo -e "\nOVERALL STATUS: HEALTHY"
    else
        echo -e "\nOVERALL STATUS: DEGRADED (review warnings above)"
    fi

    echo -e "\n====================================="
    echo "  HEALTH REPORT COMPLETE"
    echo "====================================="
}

if [ -n "$OUTPUT_FILE" ]; then
    generate_report > "$OUTPUT_FILE"
    echo "Report saved to: $OUTPUT_FILE"
else
    generate_report
fi
