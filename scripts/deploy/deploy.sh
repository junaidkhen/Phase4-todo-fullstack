#!/bin/bash
# Deploy Todo AI Chatbot to Kubernetes
# Usage: ./deploy.sh [namespace]
#
# Prerequisites:
# - Minikube running (minikube status)
# - Docker images built in Minikube (eval $(minikube docker-env) && docker build ...)
# - Secrets created (./create-secrets.sh)

set -e

NAMESPACE="${1:-todo-app}"
CHART_PATH="./helm/todo-chatbot"
RELEASE_NAME="todo-chatbot"

echo "=== Todo AI Chatbot Deployment ==="
echo "Namespace: $NAMESPACE"
echo "Chart: $CHART_PATH"
echo ""

# Step 1: Verify prerequisites
echo "[1/5] Verifying prerequisites..."
minikube status > /dev/null || { echo "ERROR: Minikube not running. Run 'minikube start'"; exit 1; }
kubectl get namespace "$NAMESPACE" > /dev/null 2>&1 || { echo "ERROR: Namespace $NAMESPACE not found. Run 'kubectl create namespace $NAMESPACE'"; exit 1; }
kubectl get secret todo-secrets -n "$NAMESPACE" > /dev/null 2>&1 || { echo "ERROR: Secret todo-secrets not found. Run './create-secrets.sh'"; exit 1; }
echo "  Prerequisites verified"

# Step 2: Switch to Minikube Docker
echo "[2/5] Configuring Docker environment..."
eval $(minikube docker-env)
docker images | grep -q "todo-backend.*local" || { echo "ERROR: todo-backend:local image not found. Build it first."; exit 1; }
docker images | grep -q "todo-frontend.*local" || { echo "ERROR: todo-frontend:local image not found. Build it first."; exit 1; }
echo "  Docker images verified"

# Step 3: Lint Helm chart
echo "[3/5] Linting Helm chart..."
helm lint "$CHART_PATH"

# Step 4: Deploy or upgrade
echo "[4/5] Deploying Helm chart..."
if helm list -n "$NAMESPACE" | grep -q "$RELEASE_NAME"; then
    echo "  Upgrading existing release..."
    helm upgrade "$RELEASE_NAME" "$CHART_PATH" --namespace "$NAMESPACE" --wait --timeout 5m
else
    echo "  Installing new release..."
    helm install "$RELEASE_NAME" "$CHART_PATH" --namespace "$NAMESPACE" --wait --timeout 5m
fi

# Step 5: Verify deployment
echo "[5/5] Verifying deployment..."
kubectl get pods -n "$NAMESPACE"
echo ""
kubectl get svc -n "$NAMESPACE"

echo ""
echo "=== Deployment Complete ==="
echo ""
echo "Access the frontend:"
echo "  minikube service todo-frontend -n $NAMESPACE"
echo "  OR"
echo "  kubectl port-forward svc/todo-frontend 3000:3000 -n $NAMESPACE"
echo ""
echo "Check Helm status:"
echo "  helm status $RELEASE_NAME -n $NAMESPACE"
