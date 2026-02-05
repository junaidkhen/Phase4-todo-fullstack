#!/bin/bash
# Verify Todo AI Chatbot deployment
# Usage: ./verify.sh [namespace]

set -e

NAMESPACE="${1:-todo-app}"

echo "=== Todo AI Chatbot Verification ==="
echo "Namespace: $NAMESPACE"
echo ""

PASS_COUNT=0
FAIL_COUNT=0

check() {
    local name="$1"
    local cmd="$2"
    local expected="$3"

    printf "%-50s" "Checking: $name..."
    result=$(eval "$cmd" 2>/dev/null || echo "FAILED")

    if [[ "$result" == *"$expected"* ]]; then
        echo "[PASS]"
        ((PASS_COUNT++))
    else
        echo "[FAIL]"
        ((FAIL_COUNT++))
    fi
}

echo "=== Deployment Health ==="
check "Namespace exists" "kubectl get namespace $NAMESPACE -o name" "namespace/$NAMESPACE"
check "Secret exists" "kubectl get secret todo-secrets -n $NAMESPACE -o name" "secret/todo-secrets"
check "Helm release deployed" "helm status todo-chatbot -n $NAMESPACE -o json | grep -o '\"status\":\"deployed\"'" "deployed"
check "Backend pod running" "kubectl get pods -l app=todo-backend -n $NAMESPACE -o jsonpath='{.items[0].status.phase}'" "Running"
check "Frontend pod running" "kubectl get pods -l app=todo-frontend -n $NAMESPACE -o jsonpath='{.items[0].status.phase}'" "Running"
check "Backend ready 1/1" "kubectl get pods -l app=todo-backend -n $NAMESPACE -o jsonpath='{.items[0].status.containerStatuses[0].ready}'" "true"
check "Frontend ready 1/1" "kubectl get pods -l app=todo-frontend -n $NAMESPACE -o jsonpath='{.items[0].status.containerStatuses[0].ready}'" "true"

echo ""
echo "=== Configuration Compliance ==="
check "Backend has resource limits" "kubectl get pods -l app=todo-backend -n $NAMESPACE -o jsonpath='{.items[0].spec.containers[0].resources.limits.memory}'" "512Mi"
check "Frontend has resource limits" "kubectl get pods -l app=todo-frontend -n $NAMESPACE -o jsonpath='{.items[0].spec.containers[0].resources.limits.memory}'" "256Mi"
check "Backend has readiness probe" "kubectl get pods -l app=todo-backend -n $NAMESPACE -o jsonpath='{.items[0].spec.containers[0].readinessProbe.httpGet.path}'" "/health"
check "Frontend has readiness probe" "kubectl get pods -l app=todo-frontend -n $NAMESPACE -o jsonpath='{.items[0].spec.containers[0].readinessProbe.httpGet.path}'" "/"

echo ""
echo "=== Connectivity ==="
check "Backend service exists" "kubectl get svc todo-backend -n $NAMESPACE -o name" "service/todo-backend"
check "Frontend service exists" "kubectl get svc todo-frontend -n $NAMESPACE -o name" "service/todo-frontend"
check "Frontend NodePort configured" "kubectl get svc todo-frontend -n $NAMESPACE -o jsonpath='{.spec.type}'" "NodePort"

echo ""
echo "=== Summary ==="
echo "Passed: $PASS_COUNT"
echo "Failed: $FAIL_COUNT"
echo ""

if [ $FAIL_COUNT -eq 0 ]; then
    echo "All checks passed! Deployment is healthy."
    exit 0
else
    echo "Some checks failed. Review the issues above."
    exit 1
fi
