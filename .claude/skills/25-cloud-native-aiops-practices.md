# Cloud-Native Best Practices with AIOps (kagent)

## Overview
Building production-ready cloud-native applications with stateless architecture, proper configuration management, health checks, resource optimization, and AI-powered operations insights using kagent. This skill demonstrates modern DevOps thinking required for hackathon evaluations.

## Key Features
- **Stateless Design**: No local state, external data stores
- **Config as Code**: Secrets and ConfigMaps for configuration
- **Health Probes**: Readiness and liveness checks
- **Resource Management**: Requests, limits, and optimization
- **AIOps Integration**: kagent for intelligent recommendations

## The 12-Factor App Principles (Cloud-Native)

| Factor | Description | Implementation |
|--------|-------------|----------------|
| Codebase | One codebase, many deploys | Git repo with Helm values per env |
| Dependencies | Explicitly declare | requirements.txt, package.json |
| Config | Store in environment | ConfigMaps, Secrets |
| Backing Services | Treat as attached resources | Neon DB via DATABASE_URL |
| Build, Release, Run | Strict separation | Docker build → Helm release → K8s run |
| Processes | Stateless processes | No local file storage |
| Port Binding | Export via port | Container EXPOSE, Service port |
| Concurrency | Scale via processes | HPA, replicas |
| Disposability | Fast startup, graceful shutdown | Health probes, SIGTERM handling |
| Dev/Prod Parity | Keep environments similar | Same Docker image, different values |
| Logs | Treat as event streams | stdout/stderr, no file logs |
| Admin Processes | Run as one-off processes | Kubernetes Jobs, init containers |

## Stateless Application Design

### Do's and Don'ts
```yaml
# BAD: Local state
app:
  sessions: "file:/tmp/sessions"  # Lost on pod restart
  uploads: "/app/uploads"          # Lost on pod restart
  cache: "memory"                  # Not shared across pods

# GOOD: External state
app:
  sessions: "redis://redis:6379"   # External session store
  uploads: "s3://bucket/uploads"   # Object storage
  cache: "redis://redis:6379"      # Shared cache
  database: "${DATABASE_URL}"      # External database
```

### Todo Chatbot Stateless Design
```python
# main.py - Stateless FastAPI
from fastapi import FastAPI
import os

app = FastAPI()

# Config from environment (not hardcoded)
DATABASE_URL = os.getenv("DATABASE_URL")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

# No local file storage
# No in-memory session state
# All state in Neon PostgreSQL
```

## Secrets Management

### Creating Secrets
```bash
# From literal values
kubectl create secret generic todo-secrets \
  --from-literal=database-url=$DATABASE_URL \
  --from-literal=gemini-api-key=$GEMINI_API_KEY \
  --from-literal=better-auth-secret=$BETTER_AUTH_SECRET

# From file
kubectl create secret generic todo-secrets \
  --from-file=.env

# From YAML
kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: todo-secrets
type: Opaque
stringData:
  database-url: "postgresql://user:pass@host/db"
  gemini-api-key: "AIzaSy..."
  better-auth-secret: "random-secret-string"
EOF
```

### Using Secrets in Deployment
```yaml
# Individual env vars from secret
env:
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: todo-secrets
        key: database-url
  - name: GEMINI_API_KEY
    valueFrom:
      secretKeyRef:
        name: todo-secrets
        key: gemini-api-key

# All keys as env vars
envFrom:
  - secretRef:
      name: todo-secrets
```

## ConfigMaps for Non-Sensitive Config

### Creating ConfigMaps
```bash
# From literal
kubectl create configmap todo-config \
  --from-literal=LOG_LEVEL=INFO \
  --from-literal=PYTHONUNBUFFERED=1

# From file
kubectl create configmap todo-config \
  --from-file=config.json
```

### ConfigMap YAML
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: todo-config
data:
  LOG_LEVEL: "INFO"
  PYTHONUNBUFFERED: "1"
  CORS_ORIGINS: "http://localhost:3000,https://todo.local"
  API_VERSION: "v1"
```

### Using ConfigMaps
```yaml
env:
  - name: LOG_LEVEL
    valueFrom:
      configMapKeyRef:
        name: todo-config
        key: LOG_LEVEL

# Or all at once
envFrom:
  - configMapRef:
      name: todo-config
```

## Health Probes

### Liveness Probe (Is container alive?)
```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 8000
  initialDelaySeconds: 30    # Wait before first check
  periodSeconds: 10          # Check every 10s
  timeoutSeconds: 5          # Timeout per check
  failureThreshold: 3        # Restart after 3 failures
  successThreshold: 1        # 1 success = healthy
```

### Readiness Probe (Is container ready for traffic?)
```yaml
readinessProbe:
  httpGet:
    path: /health
    port: 8000
  initialDelaySeconds: 5     # Start checking early
  periodSeconds: 5           # Check frequently
  timeoutSeconds: 3          # Quick timeout
  failureThreshold: 3        # Remove from service after 3 failures
  successThreshold: 1        # 1 success = ready
```

### Startup Probe (For slow-starting containers)
```yaml
startupProbe:
  httpGet:
    path: /health
    port: 8000
  initialDelaySeconds: 0
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 30       # 30 * 10s = 5 min max startup
  successThreshold: 1
```

### FastAPI Health Endpoint
```python
# backend/main.py
from fastapi import FastAPI
from sqlalchemy import text

app = FastAPI()

@app.get("/health")
async def health_check():
    # Check database connection
    try:
        async with engine.connect() as conn:
            await conn.execute(text("SELECT 1"))
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        return {"status": "unhealthy", "database": str(e)}, 503
```

## Resource Requests and Limits

### Understanding Resources
```yaml
resources:
  requests:          # Minimum guaranteed
    cpu: "250m"      # 0.25 CPU cores
    memory: "256Mi"  # 256 MiB RAM
  limits:            # Maximum allowed
    cpu: "500m"      # 0.5 CPU cores
    memory: "512Mi"  # 512 MiB RAM
```

### Resource Units
| Resource | Unit | Example | Meaning |
|----------|------|---------|---------|
| CPU | millicores | 500m | 0.5 CPU cores |
| CPU | cores | 1 | 1 full CPU core |
| Memory | Mi | 256Mi | 256 mebibytes |
| Memory | Gi | 1Gi | 1 gibibyte |

### Recommended for Todo Chatbot
```yaml
# Backend (FastAPI + Gemini)
resources:
  requests:
    cpu: "250m"
    memory: "256Mi"
  limits:
    cpu: "500m"
    memory: "512Mi"

# Frontend (Next.js)
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "300m"
    memory: "256Mi"
```

## kagent AIOps Commands

### Cluster Analysis
```bash
# Overall cluster health
kagent "analyze cluster health"

# Resource optimization
kagent "optimize resource allocation"

# Specific deployment analysis
kagent "analyze todo-backend deployment"

# Cost optimization
kagent "suggest cost optimizations for my cluster"
```

### Security Analysis
```bash
# Security audit
kagent "security audit for default namespace"

# Check for misconfigurations
kagent "find security misconfigurations"

# RBAC analysis
kagent "analyze RBAC permissions"
```

### Performance Analysis
```bash
# Performance bottlenecks
kagent "identify performance bottlenecks"

# Network analysis
kagent "analyze network policies and traffic"

# Storage analysis
kagent "check storage utilization"
```

### Example kagent Output
```
$ kagent "optimize resource allocation"

Analysis Results:
-----------------
1. todo-backend deployment:
   - Current: cpu=1000m, memory=1Gi
   - Recommended: cpu=500m, memory=512Mi
   - Reason: Average usage is 23% CPU, 45% memory

2. todo-frontend deployment:
   - Current: cpu=500m, memory=512Mi
   - Recommended: cpu=200m, memory=256Mi
   - Reason: Static site with low resource usage

3. Cluster-wide:
   - Consider enabling HPA for todo-backend
   - Add PodDisruptionBudget for high availability

Actions:
kubectl patch deployment todo-backend -p '{"spec":{"template":{"spec":{"containers":[{"name":"todo-backend","resources":{"requests":{"cpu":"250m","memory":"256Mi"},"limits":{"cpu":"500m","memory":"512Mi"}}}]}}}}'
```

## Complete Deployment Example

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: todo-backend
  labels:
    app: todo-backend
spec:
  replicas: 2
  selector:
    matchLabels:
      app: todo-backend
  template:
    metadata:
      labels:
        app: todo-backend
    spec:
      containers:
        - name: todo-backend
          image: todo-backend:latest
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8000

          # Environment from ConfigMap and Secret
          envFrom:
            - configMapRef:
                name: todo-config
            - secretRef:
                name: todo-secrets

          # Resource management
          resources:
            requests:
              cpu: "250m"
              memory: "256Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"

          # Health probes
          livenessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 30
            periodSeconds: 10
            failureThreshold: 3

          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 5
            periodSeconds: 5
            failureThreshold: 3

          # Graceful shutdown
          lifecycle:
            preStop:
              exec:
                command: ["/bin/sh", "-c", "sleep 10"]

      # Pod-level settings
      terminationGracePeriodSeconds: 30
```

## Quick Practice Exercise

```bash
# 1. Add probes to your Helm chart values.yaml
# 2. Add resource limits
# 3. Deploy to Minikube
helm upgrade --install todo-backend ./helm/backend

# 4. Run kagent analysis
kagent "analyze cluster health"

# 5. Follow suggestions (e.g., adjust CPU limits)
kubectl patch deployment todo-backend -p '...'

# 6. Verify improvements
kubectl top pods
kagent "verify optimization changes"
```

## Phase IV Relevance
- **Cloud-Native Thinking**: Demonstrates modern DevOps practices
- **AIOps Integration**: Shows use of AI tools for operations
- **Production Readiness**: Health checks, resource management
- **Hackathon Points**: Evaluators look for these best practices

## Best Practices Checklist
- [ ] Application is stateless (no local file/session storage)
- [ ] All config via environment variables
- [ ] Secrets in Kubernetes Secrets, not ConfigMaps
- [ ] Liveness probe configured
- [ ] Readiness probe configured
- [ ] Resource requests set (for scheduling)
- [ ] Resource limits set (for protection)
- [ ] Graceful shutdown handling
- [ ] Logs to stdout/stderr
- [ ] Health endpoint implemented
- [ ] kagent analysis run and recommendations applied
