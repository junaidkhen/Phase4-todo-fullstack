# Helm Chart Authoring & Templating

## Overview
Creating reusable, configurable Kubernetes deployments using Helm charts with AI-assisted template generation through kubectl-ai. This skill covers Chart.yaml structure, values.yaml configuration, and template patterns for deployments, services, and ingress resources.

## Key Features
- **Chart Structure**: Organized Helm chart with templates, values, and metadata
- **Reusable Values**: Configurable deployments through values.yaml
- **kubectl-ai Integration**: AI-generated Helm templates for rapid prototyping
- **Template Functions**: Helm templating with Go template syntax
- **Release Management**: Versioned deployments with rollback capability

## Application in This Project
- FastAPI backend Helm chart (`helm/backend/`)
- Next.js frontend Helm chart (`helm/frontend/`)
- Umbrella chart for full-stack deployment
- Environment-specific values (dev, staging, prod)
- Secret management for Gemini API keys and database URLs

## kubectl-ai Commands
```bash
# Generate Helm chart for FastAPI backend
kubectl-ai "create Helm chart for FastAPI backend with 2 replicas"

# Add ingress configuration
kubectl-ai "add ingress template to Helm chart for backend service"

# Configure HPA (Horizontal Pod Autoscaler)
kubectl-ai "add HPA to Helm chart with min 2 max 5 replicas at 70% CPU"

# Add secrets template
kubectl-ai "add secrets template for DATABASE_URL and GEMINI_API_KEY"
```

## Helm Chart Directory Structure
```
helm/
├── backend/
│   ├── Chart.yaml
│   ├── values.yaml
│   ├── templates/
│   │   ├── _helpers.tpl
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── ingress.yaml
│   │   ├── secret.yaml
│   │   └── configmap.yaml
│   └── .helmignore
├── frontend/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
└── todo-fullstack/          # Umbrella chart
    ├── Chart.yaml
    ├── values.yaml
    └── charts/
```

## Chart.yaml Pattern
```yaml
apiVersion: v2
name: todo-backend
description: FastAPI backend for Todo Chatbot with Gemini AI
type: application
version: 0.1.0
appVersion: "1.0.0"
keywords:
  - fastapi
  - todo
  - gemini
maintainers:
  - name: Junaid
```

## values.yaml Pattern
```yaml
replicaCount: 2

image:
  repository: todo-backend
  pullPolicy: IfNotPresent
  tag: "latest"

service:
  type: ClusterIP
  port: 8000

ingress:
  enabled: true
  className: nginx
  hosts:
    - host: api.todo.local
      paths:
        - path: /
          pathType: Prefix

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 250m
    memory: 256Mi

# Environment variables
env:
  PYTHONUNBUFFERED: "1"
  LOG_LEVEL: "INFO"

# Secrets (provided at deploy time)
secrets:
  databaseUrl: ""
  geminiApiKey: ""
  betterAuthSecret: ""

autoscaling:
  enabled: true
  minReplicas: 2
  maxReplicas: 5
  targetCPUUtilizationPercentage: 70
```

## Deployment Template Pattern
```yaml
# templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "todo-backend.fullname" . }}
  labels:
    {{- include "todo-backend.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "todo-backend.selectorLabels" . | nindent 6 }}
  template:
    spec:
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - containerPort: {{ .Values.service.port }}
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: {{ include "todo-backend.fullname" . }}-secret
                  key: database-url
            - name: GEMINI_API_KEY
              valueFrom:
                secretKeyRef:
                  name: {{ include "todo-backend.fullname" . }}-secret
                  key: gemini-api-key
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
```

## Helm Commands Reference
```bash
# Create new chart
helm create todo-backend

# Lint chart
helm lint ./helm/backend

# Dry run
helm install backend ./helm/backend --dry-run --debug

# Install with secrets
helm install backend ./helm/backend \
  --set secrets.databaseUrl=$DATABASE_URL \
  --set secrets.geminiApiKey=$GEMINI_API_KEY

# Upgrade release
helm upgrade backend ./helm/backend --reuse-values

# Rollback
helm rollback backend 1
```

## Quick Practice Tips
1. Start Minikube: `minikube start`
2. Run `kubectl-ai "create Helm chart for a simple FastAPI service"`
3. Add GEMINI_API_KEY and DATABASE_URL to values.yaml
4. Validate with `helm install backend ./chart --dry-run`
5. Deploy and verify with `kubectl get pods`

## Phase IV Relevance
- **Step 1**: Create Helm chart structure for backend
- **Step 2**: Create Helm chart structure for frontend
- **Step 3**: Configure values.yaml with environment settings
- **Step 4**: Create umbrella chart for full-stack deployment
- **Step 5**: Deploy to Minikube and validate

## Best Practices
- Use `_helpers.tpl` for reusable template functions
- Never hardcode secrets in values.yaml
- Pin chart and app versions
- Use resource limits
- Implement health checks (liveness + readiness probes)
- Separate values files per environment
- Document all configurable values
