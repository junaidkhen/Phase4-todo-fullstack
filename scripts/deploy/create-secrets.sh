#!/bin/bash
# Create Kubernetes secrets for Todo Chatbot application
# Usage: ./create-secrets.sh [namespace]
#
# This script reads from backend/.env and creates the todo-secrets secret
# WARNING: Do not commit this script with hardcoded secrets

set -e

NAMESPACE="${1:-todo-app}"

echo "Creating secrets in namespace: $NAMESPACE"

# Check if namespace exists
if ! kubectl get namespace "$NAMESPACE" &>/dev/null; then
    echo "Creating namespace $NAMESPACE..."
    kubectl create namespace "$NAMESPACE"
fi

# Check if secret already exists
if kubectl get secret todo-secrets -n "$NAMESPACE" &>/dev/null; then
    echo "Secret todo-secrets already exists in $NAMESPACE"
    echo "To recreate, first delete with: kubectl delete secret todo-secrets -n $NAMESPACE"
    exit 1
fi

# Read environment variables (prompt if not set)
if [ -z "$GEMINI_API_KEY" ]; then
    read -p "Enter GEMINI_API_KEY: " GEMINI_API_KEY
fi

if [ -z "$DATABASE_URL" ]; then
    read -p "Enter DATABASE_URL: " DATABASE_URL
fi

if [ -z "$BETTER_AUTH_SECRET" ]; then
    read -p "Enter BETTER_AUTH_SECRET: " BETTER_AUTH_SECRET
fi

# Create the secret
kubectl create secret generic todo-secrets \
    --namespace "$NAMESPACE" \
    --from-literal=GEMINI_API_KEY="$GEMINI_API_KEY" \
    --from-literal=DATABASE_URL="$DATABASE_URL" \
    --from-literal=BETTER_AUTH_SECRET="$BETTER_AUTH_SECRET"

echo "Secret todo-secrets created successfully in $NAMESPACE"

# Verify
echo ""
echo "Verification:"
kubectl get secret todo-secrets -n "$NAMESPACE"

# Clear terminal history for security
echo ""
echo "SECURITY: Consider running 'history -c' to clear terminal history"
