# Todo AI Chatbot - Kubernetes Deployment Guide

This guide covers deploying the Todo AI Chatbot application to a local Minikube cluster using Helm.

## Prerequisites

Before deploying, ensure you have:

1. **Minikube** running with Docker driver
2. **kubectl** configured for Minikube
3. **Helm 3.x** installed
4. **Docker images** built in Minikube's Docker daemon

### Verify Prerequisites

```bash
# Check Minikube is running
minikube status
# Expected: host, kubelet, apiserver all Running

# Check kubectl context
kubectl config current-context
# Expected: minikube

# Check Helm version
helm version
# Expected: v3.x.x

# Switch to Minikube Docker and verify images
eval $(minikube docker-env)
docker images | grep todo-
# Expected: todo-backend:local, todo-frontend:local
```

## Quick Start

### 1. Create Namespace

```bash
kubectl create namespace todo-app
```

### 2. Create Secrets

Create Kubernetes secrets with your actual credentials:

```bash
kubectl create secret generic todo-secrets \
  --namespace todo-app \
  --from-literal=GEMINI_API_KEY="your-gemini-api-key" \
  --from-literal=DATABASE_URL="postgresql://user:pass@host/db?sslmode=require" \
  --from-literal=BETTER_AUTH_SECRET="your-32-character-secret"
```

**Security Note**: Never commit actual secrets to git. Clear terminal history after running:
```bash
history -c
```

### 3. Deploy with Helm

```bash
helm install todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --wait \
  --timeout 5m
```

### 4. Verify Deployment

```bash
# Check pods are running
kubectl get pods -n todo-app
# Expected: Both pods 1/1 Running

# Check services
kubectl get svc -n todo-app
```

### 5. Access the Application

**Option A: Minikube Service (Recommended)**
```bash
minikube service todo-frontend -n todo-app
# Opens browser to frontend
```

**Option B: Port-Forward**
```bash
kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app
# Access: http://localhost:3000
```

## Configuration

### Values File

The Helm chart can be customized via `values.yaml`:

| Parameter | Default | Description |
|-----------|---------|-------------|
| `backend.replicaCount` | 1 | Number of backend replicas |
| `backend.resources.requests.memory` | 256Mi | Backend memory request |
| `backend.resources.limits.memory` | 512Mi | Backend memory limit |
| `frontend.replicaCount` | 1 | Number of frontend replicas |
| `frontend.resources.requests.memory` | 128Mi | Frontend memory request |
| `frontend.resources.limits.memory` | 256Mi | Frontend memory limit |

### Custom Values

Create a custom values file:

```yaml
# values-custom.yaml
backend:
  replicaCount: 2
  resources:
    limits:
      memory: 1Gi
```

Deploy with custom values:
```bash
helm install todo-chatbot ./helm/todo-chatbot \
  -f ./helm/todo-chatbot/values-custom.yaml \
  --namespace todo-app --wait
```

## Updating the Deployment

### Upgrade with Helm

```bash
helm upgrade todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --wait
```

### Rollback

```bash
# View history
helm history todo-chatbot -n todo-app

# Rollback to previous revision
helm rollback todo-chatbot 1 -n todo-app
```

## Cleanup

### Uninstall

```bash
# Uninstall Helm release
helm uninstall todo-chatbot -n todo-app

# Delete secrets
kubectl delete secret todo-secrets -n todo-app

# Delete namespace (complete cleanup)
kubectl delete namespace todo-app
```

## Troubleshooting

See [TROUBLESHOOTING-DEPLOYMENT.md](./TROUBLESHOOTING-DEPLOYMENT.md) for common issues and solutions.

### Quick Diagnosis

```bash
# Check pod status
kubectl get pods -n todo-app

# View logs
kubectl logs -l app=todo-backend -n todo-app --tail=50

# Check events
kubectl get events -n todo-app --sort-by='.lastTimestamp'

# Describe pod
kubectl describe pod -l app=todo-backend -n todo-app
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                       Minikube Cluster                       │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                    todo-app namespace                   │ │
│  │                                                         │ │
│  │  ┌──────────────────┐     ┌──────────────────┐         │ │
│  │  │  todo-frontend   │     │   todo-backend   │         │ │
│  │  │   (Next.js)      │────▶│   (FastAPI)      │         │ │
│  │  │   NodePort:30080 │     │   ClusterIP:8000 │         │ │
│  │  └──────────────────┘     └──────────────────┘         │ │
│  │                                  │                      │ │
│  │                                  ▼                      │ │
│  │                           ┌──────────────┐              │ │
│  │                           │ todo-secrets │              │ │
│  │                           └──────────────┘              │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                  │                           │
└──────────────────────────────────┼───────────────────────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │  External Services          │
                    │  - Neon PostgreSQL          │
                    │  - Gemini API               │
                    └─────────────────────────────┘
```
