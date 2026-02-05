# Deployment Troubleshooting Guide

This guide covers common deployment issues and their solutions for the Todo AI Chatbot application on Kubernetes.

## Quick Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app

# Check events for issues
kubectl get events -n todo-app --sort-by='.lastTimestamp'

# View pod logs
kubectl logs -l app=todo-backend -n todo-app --tail=50
kubectl logs -l app=todo-frontend -n todo-app --tail=50

# Describe pod for detailed info
kubectl describe pod -l app=todo-backend -n todo-app
kubectl describe pod -l app=todo-frontend -n todo-app
```

## Common Issues

### 1. CrashLoopBackOff

**Symptoms**: Pod keeps restarting, status shows `CrashLoopBackOff`

**Diagnosis**:
```bash
# Check logs from previous container instance
kubectl logs <pod-name> -n todo-app --previous

# Check pod description for exit codes
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Last State"
```

**Common Causes**:
- Missing environment variables (secret not found)
- Application startup error
- Permission issues (non-root user can't access files)

**Solutions**:
```bash
# Verify secrets exist
kubectl get secret todo-secrets -n todo-app

# Check secret keys
kubectl get secret todo-secrets -n todo-app -o jsonpath='{.data}' | python3 -c "import sys,json; print(list(json.load(sys.stdin).keys()))"

# Recreate secrets if needed
kubectl delete secret todo-secrets -n todo-app
kubectl create secret generic todo-secrets --namespace todo-app \
  --from-literal=GEMINI_API_KEY="..." \
  --from-literal=DATABASE_URL="..." \
  --from-literal=BETTER_AUTH_SECRET="..."

# Restart deployment
kubectl rollout restart deployment todo-backend -n todo-app
```

### 2. Pending Pod

**Symptoms**: Pod stuck in `Pending` status

**Diagnosis**:
```bash
kubectl describe pod <pod-name> -n todo-app | grep -A 10 Events
```

**Common Causes**:
- Insufficient resources in cluster
- Image pull issues
- Node selector/affinity mismatch

**Solutions**:
```bash
# Check node resources
kubectl describe node minikube | grep -A 5 "Allocated resources"

# Reduce resource requests in values.yaml
# backend.resources.requests.memory: "128Mi"

# Upgrade Helm chart
helm upgrade todo-chatbot ./helm/todo-chatbot -n todo-app --wait
```

### 3. ImagePullBackOff

**Symptoms**: Pod shows `ImagePullBackOff` or `ErrImagePull`

**Diagnosis**:
```bash
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Failed"
```

**Solutions**:
```bash
# Ensure Minikube Docker is configured
eval $(minikube docker-env)

# Verify images exist
docker images | grep todo-

# Rebuild images if missing
docker build -t todo-backend:local ./backend
docker build -t todo-frontend:local ./frontend

# Restart pods
kubectl rollout restart deployment -n todo-app
```

### 4. Service Not Accessible

**Symptoms**: Cannot reach frontend or backend service

**Diagnosis**:
```bash
# Check service endpoints
kubectl get endpoints -n todo-app

# Verify service configuration
kubectl describe svc todo-frontend -n todo-app
```

**Solutions**:
```bash
# Use port-forward for testing
kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app

# Use minikube service for NodePort access
minikube service todo-frontend -n todo-app
```

### 5. Secrets Not Found

**Symptoms**: Pod fails with "secret not found" error

**Diagnosis**:
```bash
kubectl describe pod <pod-name> -n todo-app | grep -i secret
kubectl get events -n todo-app | grep -i secret
```

**Solutions**:
```bash
# Create secrets BEFORE Helm install
kubectl create secret generic todo-secrets --namespace todo-app \
  --from-literal=GEMINI_API_KEY="your-key" \
  --from-literal=DATABASE_URL="your-db-url" \
  --from-literal=BETTER_AUTH_SECRET="your-secret"

# Verify secret exists
kubectl get secret todo-secrets -n todo-app
```

## Helm Rollback

If deployment causes issues, rollback to previous version:

```bash
# View release history
helm history todo-chatbot -n todo-app

# Rollback to previous revision
helm rollback todo-chatbot 1 -n todo-app

# Verify rollback
helm status todo-chatbot -n todo-app
```

## Clean Reinstall

For a complete fresh start:

```bash
# Uninstall Helm release
helm uninstall todo-chatbot -n todo-app

# Delete secrets
kubectl delete secret todo-secrets -n todo-app

# Delete namespace (complete cleanup)
kubectl delete namespace todo-app

# Start fresh
kubectl create namespace todo-app
kubectl create secret generic todo-secrets --namespace todo-app ...
helm install todo-chatbot ./helm/todo-chatbot -n todo-app --wait
```

## AI-Assisted Troubleshooting

If kubectl-ai is available:

```bash
# Diagnose pod issues
kubectl-ai "why is todo-backend pod not starting in todo-app namespace"

# Check service connectivity
kubectl-ai "can todo-frontend reach todo-backend service in todo-app"

# Get optimization suggestions
kubectl-ai "suggest resource limits for pods in todo-app based on usage"
```
