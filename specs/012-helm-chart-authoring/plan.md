# Implementation Plan: Helm Chart Authoring (Chunk B)

**Branch**: `012-helm-chart-authoring` | **Date**: 2026-01-31 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/012-helm-chart-authoring/spec.md`
**Skill Demonstrated**: 2. Helm Chart Authoring & Templating (with kubectl-ai help)

## Summary

Create a production-ready Helm chart for deploying the Todo AI Chatbot on Kubernetes. The chart packages backend (FastAPI) and frontend (Next.js) deployments with configurable replicas, services, secrets, health probes, and resource limits. This plan follows Phase IV constitution principles with AI-assisted template generation where available.

## Technical Context

**Language/Version**: Helm 3.x, Kubernetes YAML
**Primary Dependencies**: Helm CLI, kubectl, kubectl-ai (optional)
**Storage**: External Neon PostgreSQL (referenced via secrets)
**Testing**: `helm lint`, `helm template`, `helm install --dry-run`
**Target Platform**: Minikube local Kubernetes cluster
**Project Type**: Helm chart (infrastructure as code)
**Performance Goals**: Install < 2 min, pods Ready < 60 sec
**Constraints**: Local images (imagePullPolicy: IfNotPresent), NodePort for Minikube
**Scale/Scope**: Single replica default, scalable via values

## Constitution Check

*GATE: Must pass before implementation. Per Phase IV Constitution.*

| Principle | Compliance | Evidence |
|-----------|------------|----------|
| I. Spec-Driven Development | PASS | This plan derived from approved spec.md |
| II. AI-Assisted DevOps First | PASS | kubectl-ai usage documented throughout |
| III. Stateless Container Design | PASS | No PVCs, external DB only |
| IV. Security Through Secrets | PASS | K8s Secret resource for all credentials |
| V. Resource-Efficient | PASS | Resource requests/limits defined per FR-022-026 |
| VI. Production-Ready Config | PASS | Readiness/liveness probes per FR-017-021 |
| VII. Iterative Refinement | PASS | helm lint/template validation steps |

## Project Structure

### Documentation (this feature)

```text
specs/012-helm-chart-authoring/
├── spec.md              # Feature specification (exists)
├── plan.md              # This file
├── research.md          # Phase 0 research (below)
├── checklists/          # Validation checklists (exists)
└── tasks.md             # Phase 2 output (/sp.tasks command)
```

### Source Code (repository root)

```text
helm/
└── todo-chatbot/           # Helm chart (TO CREATE)
    ├── .helmignore         # Files to exclude from packaging
    ├── Chart.yaml          # Chart metadata
    ├── values.yaml         # Default configuration
    ├── README.md           # Chart documentation
    └── templates/          # Kubernetes manifests
        ├── NOTES.txt               # Post-install instructions
        ├── _helpers.tpl            # Template helper functions
        ├── namespace.yaml          # Namespace definition
        ├── configmap.yaml          # Non-sensitive config
        ├── secret.yaml             # Sensitive credentials
        ├── backend-deployment.yaml # Backend workload
        ├── backend-service.yaml    # Backend network exposure
        ├── frontend-deployment.yaml# Frontend workload
        └── frontend-service.yaml   # Frontend network exposure
```

---

# Chunk B Implementation Plan

## Phase 0: Prerequisites & Verification

### Step 1: Verify Helm CLI Installation

**Description**: Ensure Helm 3.x is installed and accessible.

**Actions**:
```bash
# 1.1 Check Helm version
helm version
# Expected: version.BuildInfo{Version:"v3.x.x", ...}

# 1.2 Verify Helm can access cluster
helm list
# Expected: empty list or existing releases (no error)

# 1.3 Check kubectl-ai availability (optional)
kubectl-ai --help 2>/dev/null || echo "kubectl-ai not available, using manual templates"
```

**Verification**: Helm v3.x responds, kubectl context is valid.

**Fallback**: If Helm not installed, run `brew install helm` (Mac) or download from helm.sh.

---

### Step 2: Verify Minikube and Images

**Description**: Confirm Minikube is running and Docker images from Chunk A are available.

**Actions**:
```bash
# 2.1 Check Minikube status
minikube status
# Expected: host: Running, kubelet: Running, apiserver: Running

# 2.2 Switch to Minikube's Docker daemon
eval $(minikube docker-env)

# 2.3 Verify images exist
docker images | grep todo-
# Expected:
# todo-backend    local    <image-id>    <size>
# todo-frontend   local    <image-id>    <size>
```

**Verification**: Both images present in Minikube's Docker.

**Fallback**: If images missing, return to Chunk A and build them.

---

## Phase 1: Chart Structure & Metadata

### Step 3: Create Chart Directory Structure

**Description**: Initialize the Helm chart directory structure.

**Actions**:
```bash
# 3.1 Create chart directories
mkdir -p helm/todo-chatbot/templates

# 3.2 Verify structure
tree helm/
# Expected:
# helm/
# └── todo-chatbot/
#     └── templates/
```

**Alternative with kubectl-ai** (if available):
```bash
kubectl-ai "create a helm chart scaffold for a todo-chatbot application with backend and frontend"
# Review and apply suggestions
```

---

### Step 4: Create Chart.yaml

**Description**: Define chart metadata including version and description.

**Actions**:
```yaml
# 4.1 Create helm/todo-chatbot/Chart.yaml
apiVersion: v2
name: todo-chatbot
description: AI-powered Todo Chatbot with FastAPI backend and Next.js frontend
type: application
version: 0.1.0
appVersion: "1.0.0"
maintainers:
  - name: Todo Team
keywords:
  - todo
  - chatbot
  - gemini
  - fastapi
  - nextjs
```

**Verification**: `helm lint helm/todo-chatbot` passes.

---

### Step 5: Create .helmignore

**Description**: Exclude unnecessary files from chart packaging.

**Actions**:
```text
# 5.1 Create helm/todo-chatbot/.helmignore
# Patterns to ignore when building packages
.git
.gitignore
.DS_Store
*.swp
*.bak
*.tmp
*.orig
*.md
!README.md
.idea/
.vscode/
tests/
```

---

### Step 6: Create values.yaml

**Description**: Define all configurable values with sensible defaults.

**Actions**:
```yaml
# 6.1 Create helm/todo-chatbot/values.yaml
# Todo Chatbot Helm Chart Values
# All values are overridable via --set or -f custom-values.yaml

namespace: todo-app

backend:
  replicas: 1
  image:
    repository: todo-backend
    tag: local
    pullPolicy: IfNotPresent
  service:
    type: ClusterIP
    port: 8000
  resources:
    requests:
      cpu: 250m
      memory: 256Mi
    limits:
      cpu: 500m
      memory: 512Mi
  probes:
    readiness:
      path: /health
      port: 8000
      initialDelaySeconds: 10
      periodSeconds: 5
      failureThreshold: 3
    liveness:
      path: /health
      port: 8000
      initialDelaySeconds: 15
      periodSeconds: 10
      failureThreshold: 3

frontend:
  replicas: 1
  image:
    repository: todo-frontend
    tag: local
    pullPolicy: IfNotPresent
  service:
    type: NodePort
    port: 3000
    nodePort: 30080
  resources:
    requests:
      cpu: 100m
      memory: 128Mi
    limits:
      cpu: 250m
      memory: 256Mi
  probes:
    readiness:
      path: /
      port: 3000
      initialDelaySeconds: 10
      periodSeconds: 5
      failureThreshold: 3
    liveness:
      path: /
      port: 3000
      initialDelaySeconds: 15
      periodSeconds: 10
      failureThreshold: 3
  env:
    apiUrl: "http://todo-backend:8000"

# Secrets - REPLACE these before deployment!
secrets:
  geminiApiKey: "REPLACE_WITH_ACTUAL_KEY"
  databaseUrl: "REPLACE_WITH_ACTUAL_URL"
  betterAuthSecret: "REPLACE_WITH_ACTUAL_SECRET"

# Non-sensitive configuration
config:
  logLevel: "info"
```

**Verification**: YAML syntax is valid.

---

## Phase 2: Template Helper Functions

### Step 7: Create _helpers.tpl

**Description**: Define reusable template functions for consistent naming.

**Actions**:
```text
# 7.1 Create helm/todo-chatbot/templates/_helpers.tpl
{{/*
Expand the name of the chart.
*/}}
{{- define "todo-chatbot.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "todo-chatbot.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- printf "%s" $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "todo-chatbot.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "todo-chatbot.labels" -}}
helm.sh/chart: {{ include "todo-chatbot.chart" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}

{{/*
Backend selector labels
*/}}
{{- define "todo-chatbot.backendSelectorLabels" -}}
app: todo-backend
app.kubernetes.io/name: {{ include "todo-chatbot.name" . }}-backend
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Frontend selector labels
*/}}
{{- define "todo-chatbot.frontendSelectorLabels" -}}
app: todo-frontend
app.kubernetes.io/name: {{ include "todo-chatbot.name" . }}-frontend
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Secret name
*/}}
{{- define "todo-chatbot.secretName" -}}
{{- printf "%s-secrets" (include "todo-chatbot.fullname" .) }}
{{- end }}

{{/*
ConfigMap name
*/}}
{{- define "todo-chatbot.configMapName" -}}
{{- printf "%s-config" (include "todo-chatbot.fullname" .) }}
{{- end }}
```

---

## Phase 3: Core Templates (Secrets, ConfigMap, Namespace)

### Step 8: Create namespace.yaml

**Description**: Define the namespace for the application.

**Actions**:
```yaml
# 8.1 Create helm/todo-chatbot/templates/namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
```

---

### Step 9: Create secret.yaml

**Description**: Create Kubernetes Secret for sensitive credentials.

**Actions**:
```yaml
# 9.1 Create helm/todo-chatbot/templates/secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: {{ include "todo-chatbot.secretName" . }}
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
type: Opaque
data:
  GEMINI_API_KEY: {{ .Values.secrets.geminiApiKey | b64enc | quote }}
  DATABASE_URL: {{ .Values.secrets.databaseUrl | b64enc | quote }}
  BETTER_AUTH_SECRET: {{ .Values.secrets.betterAuthSecret | b64enc | quote }}
```

**kubectl-ai Alternative** (if available):
```bash
kubectl-ai "create a kubernetes secret template for helm with GEMINI_API_KEY, DATABASE_URL, and BETTER_AUTH_SECRET as base64 encoded values from values.yaml"
```

---

### Step 10: Create configmap.yaml

**Description**: Create ConfigMap for non-sensitive configuration.

**Actions**:
```yaml
# 10.1 Create helm/todo-chatbot/templates/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "todo-chatbot.configMapName" . }}
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
data:
  LOG_LEVEL: {{ .Values.config.logLevel | quote }}
```

---

## Phase 4: Backend Templates

### Step 11: Create backend-deployment.yaml

**Description**: Define the backend deployment with probes, resources, and secret injection.

**Actions**:
```yaml
# 11.1 Create helm/todo-chatbot/templates/backend-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: todo-backend
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
    {{- include "todo-chatbot.backendSelectorLabels" . | nindent 4 }}
spec:
  replicas: {{ .Values.backend.replicas }}
  selector:
    matchLabels:
      {{- include "todo-chatbot.backendSelectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "todo-chatbot.backendSelectorLabels" . | nindent 8 }}
    spec:
      containers:
        - name: backend
          image: "{{ .Values.backend.image.repository }}:{{ .Values.backend.image.tag }}"
          imagePullPolicy: {{ .Values.backend.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.backend.service.port }}
              protocol: TCP
          env:
            - name: GEMINI_API_KEY
              valueFrom:
                secretKeyRef:
                  name: {{ include "todo-chatbot.secretName" . }}
                  key: GEMINI_API_KEY
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: {{ include "todo-chatbot.secretName" . }}
                  key: DATABASE_URL
            - name: BETTER_AUTH_SECRET
              valueFrom:
                secretKeyRef:
                  name: {{ include "todo-chatbot.secretName" . }}
                  key: BETTER_AUTH_SECRET
          envFrom:
            - configMapRef:
                name: {{ include "todo-chatbot.configMapName" . }}
          readinessProbe:
            httpGet:
              path: {{ .Values.backend.probes.readiness.path }}
              port: {{ .Values.backend.probes.readiness.port }}
            initialDelaySeconds: {{ .Values.backend.probes.readiness.initialDelaySeconds }}
            periodSeconds: {{ .Values.backend.probes.readiness.periodSeconds }}
            failureThreshold: {{ .Values.backend.probes.readiness.failureThreshold }}
          livenessProbe:
            httpGet:
              path: {{ .Values.backend.probes.liveness.path }}
              port: {{ .Values.backend.probes.liveness.port }}
            initialDelaySeconds: {{ .Values.backend.probes.liveness.initialDelaySeconds }}
            periodSeconds: {{ .Values.backend.probes.liveness.periodSeconds }}
            failureThreshold: {{ .Values.backend.probes.liveness.failureThreshold }}
          resources:
            requests:
              cpu: {{ .Values.backend.resources.requests.cpu }}
              memory: {{ .Values.backend.resources.requests.memory }}
            limits:
              cpu: {{ .Values.backend.resources.limits.cpu }}
              memory: {{ .Values.backend.resources.limits.memory }}
```

**kubectl-ai Alternative**:
```bash
kubectl-ai "create a kubernetes deployment for FastAPI backend with:
- image from values
- readiness probe on /health port 8000
- liveness probe on /health port 8000
- environment variables from secret (GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET)
- resource limits 500m CPU and 512Mi memory"
```

---

### Step 12: Create backend-service.yaml

**Description**: Define the ClusterIP service for backend.

**Actions**:
```yaml
# 12.1 Create helm/todo-chatbot/templates/backend-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: todo-backend
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
spec:
  type: {{ .Values.backend.service.type }}
  ports:
    - port: {{ .Values.backend.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "todo-chatbot.backendSelectorLabels" . | nindent 4 }}
```

---

## Phase 5: Frontend Templates

### Step 13: Create frontend-deployment.yaml

**Description**: Define the frontend deployment with probes, resources, and API URL configuration.

**Actions**:
```yaml
# 13.1 Create helm/todo-chatbot/templates/frontend-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: todo-frontend
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
    {{- include "todo-chatbot.frontendSelectorLabels" . | nindent 4 }}
spec:
  replicas: {{ .Values.frontend.replicas }}
  selector:
    matchLabels:
      {{- include "todo-chatbot.frontendSelectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "todo-chatbot.frontendSelectorLabels" . | nindent 8 }}
    spec:
      containers:
        - name: frontend
          image: "{{ .Values.frontend.image.repository }}:{{ .Values.frontend.image.tag }}"
          imagePullPolicy: {{ .Values.frontend.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.frontend.service.port }}
              protocol: TCP
          env:
            - name: NEXT_PUBLIC_API_URL
              value: {{ .Values.frontend.env.apiUrl | quote }}
          readinessProbe:
            httpGet:
              path: {{ .Values.frontend.probes.readiness.path }}
              port: {{ .Values.frontend.probes.readiness.port }}
            initialDelaySeconds: {{ .Values.frontend.probes.readiness.initialDelaySeconds }}
            periodSeconds: {{ .Values.frontend.probes.readiness.periodSeconds }}
            failureThreshold: {{ .Values.frontend.probes.readiness.failureThreshold }}
          livenessProbe:
            httpGet:
              path: {{ .Values.frontend.probes.liveness.path }}
              port: {{ .Values.frontend.probes.liveness.port }}
            initialDelaySeconds: {{ .Values.frontend.probes.liveness.initialDelaySeconds }}
            periodSeconds: {{ .Values.frontend.probes.liveness.periodSeconds }}
            failureThreshold: {{ .Values.frontend.probes.liveness.failureThreshold }}
          resources:
            requests:
              cpu: {{ .Values.frontend.resources.requests.cpu }}
              memory: {{ .Values.frontend.resources.requests.memory }}
            limits:
              cpu: {{ .Values.frontend.resources.limits.cpu }}
              memory: {{ .Values.frontend.resources.limits.memory }}
```

---

### Step 14: Create frontend-service.yaml

**Description**: Define the NodePort service for frontend external access.

**Actions**:
```yaml
# 14.1 Create helm/todo-chatbot/templates/frontend-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: todo-frontend
  namespace: {{ .Values.namespace }}
  labels:
    {{- include "todo-chatbot.labels" . | nindent 4 }}
spec:
  type: {{ .Values.frontend.service.type }}
  ports:
    - port: {{ .Values.frontend.service.port }}
      targetPort: http
      protocol: TCP
      name: http
      {{- if eq .Values.frontend.service.type "NodePort" }}
      nodePort: {{ .Values.frontend.service.nodePort }}
      {{- end }}
  selector:
    {{- include "todo-chatbot.frontendSelectorLabels" . | nindent 4 }}
```

---

## Phase 6: Documentation & Validation

### Step 15: Create NOTES.txt

**Description**: Provide post-install instructions for the user.

**Actions**:
```text
# 15.1 Create helm/todo-chatbot/templates/NOTES.txt
====================================================
  Todo Chatbot has been deployed successfully!
====================================================

Namespace: {{ .Values.namespace }}

1. Get the frontend URL:
{{- if eq .Values.frontend.service.type "NodePort" }}
   minikube service todo-frontend -n {{ .Values.namespace }}
{{- else if eq .Values.frontend.service.type "LoadBalancer" }}
   kubectl get svc todo-frontend -n {{ .Values.namespace }} -w
{{- else }}
   kubectl port-forward svc/todo-frontend 3000:{{ .Values.frontend.service.port }} -n {{ .Values.namespace }}
   Then visit: http://localhost:3000
{{- end }}

2. Check pod status:
   kubectl get pods -n {{ .Values.namespace }}

3. Check logs:
   kubectl logs -l app=todo-backend -n {{ .Values.namespace }}
   kubectl logs -l app=todo-frontend -n {{ .Values.namespace }}

4. Verify health:
   kubectl exec -it $(kubectl get pod -l app=todo-backend -n {{ .Values.namespace }} -o jsonpath='{.items[0].metadata.name}') -n {{ .Values.namespace }} -- curl -s http://localhost:8000/health

IMPORTANT: Make sure you've set the actual secret values before deploying!
```

---

### Step 16: Create Chart README.md

**Description**: Document the chart with usage instructions.

**Actions**:
```markdown
# 16.1 Create helm/todo-chatbot/README.md
# Todo Chatbot Helm Chart

AI-powered Todo Chatbot with FastAPI backend and Next.js frontend.

## Prerequisites

- Kubernetes 1.23+
- Helm 3.x
- Docker images built (todo-backend:local, todo-frontend:local)

## Installation

### 1. Create actual secrets file

```bash
cat > values-secrets.yaml << EOF
secrets:
  geminiApiKey: "your-actual-gemini-key"
  databaseUrl: "postgresql://user:pass@host/db?sslmode=require"
  betterAuthSecret: "your-32-char-secret"
EOF
```

### 2. Install the chart

```bash
helm install todo-chatbot ./helm/todo-chatbot \
  -n todo-app \
  --create-namespace \
  -f values-secrets.yaml
```

### 3. Access the application

```bash
minikube service todo-frontend -n todo-app
```

## Configuration

See `values.yaml` for all configurable options.

| Parameter | Description | Default |
|-----------|-------------|---------|
| `backend.replicas` | Backend replica count | `1` |
| `frontend.replicas` | Frontend replica count | `1` |
| `backend.resources.limits.memory` | Backend memory limit | `512Mi` |
| `frontend.service.type` | Frontend service type | `NodePort` |

## Upgrading

```bash
helm upgrade todo-chatbot ./helm/todo-chatbot -n todo-app
```

## Uninstalling

```bash
helm uninstall todo-chatbot -n todo-app
kubectl delete namespace todo-app
```
```

---

## Phase 7: Testing & Validation

### Step 17: Run helm lint

**Description**: Validate chart syntax and best practices.

**Actions**:
```bash
# 17.1 Lint the chart
helm lint helm/todo-chatbot

# Expected output:
# ==> Linting helm/todo-chatbot
# [INFO] Chart.yaml: icon is recommended
# 1 chart(s) linted, 0 chart(s) failed

# 17.2 Lint with values
helm lint helm/todo-chatbot --set secrets.geminiApiKey=test
```

**Verification**: Zero errors, minimal warnings (icon is optional).

---

### Step 18: Run helm template

**Description**: Render templates to verify YAML output.

**Actions**:
```bash
# 18.1 Render all templates
helm template todo-chatbot helm/todo-chatbot > /tmp/rendered.yaml

# 18.2 Verify output
cat /tmp/rendered.yaml | grep "kind:" | sort | uniq
# Expected:
# kind: ConfigMap
# kind: Deployment (x2)
# kind: Namespace
# kind: Secret
# kind: Service (x2)

# 18.3 Validate with kubectl
kubectl apply --dry-run=client -f /tmp/rendered.yaml
```

**Verification**: All 7 resources render correctly, kubectl validates syntax.

---

### Step 19: Run helm install --dry-run

**Description**: Simulate installation without applying to cluster.

**Actions**:
```bash
# 19.1 Dry-run with actual secrets
helm install todo-chatbot helm/todo-chatbot \
  --namespace todo-app \
  --create-namespace \
  --dry-run \
  --set secrets.geminiApiKey=test-key \
  --set secrets.databaseUrl=postgresql://test \
  --set secrets.betterAuthSecret=test-secret

# 19.2 Review rendered manifests
# Verify no REPLACE_ME values appear in output
```

**Verification**: Dry-run completes, manifests look correct.

---

## Common Pitfalls & Fixes

| Issue | Symptoms | Cause | Fix |
|-------|----------|-------|-----|
| **Template syntax error** | helm lint fails | Invalid Go template | Check {{ }} balancing, use --debug |
| **Secret not found** | Pod CrashLoopBackOff | Secret template wrong name | Verify secretKeyRef matches template |
| **Probe fails** | Pod not ready | Wrong path or port | Check probes.path and probes.port in values |
| **Resource format error** | helm install fails | Wrong format for memory/cpu | Use "256Mi" not "256" |
| **NodePort conflict** | Service fails | Port already used | Change frontend.service.nodePort |
| **Image not found** | ImagePullBackOff | Wrong image name or tag | Check image.repository and image.tag |
| **Namespace exists** | Helm errors | Namespace already created | Use helm upgrade or delete namespace |
| **Selector mismatch** | No endpoints | Labels don't match | Ensure deployment and service labels match |
| **Values not applied** | Defaults used | Wrong --set syntax | Use dot notation: --set backend.replicas=2 |
| **Base64 encoding** | Secret corrupted | Double encoding | Don't pre-encode values, template does it |

---

## Verification Checklist

### Chart Structure

- [ ] Chart.yaml exists with valid metadata
- [ ] values.yaml has all configurable options
- [ ] .helmignore excludes non-essential files
- [ ] _helpers.tpl has reusable functions
- [ ] All 8 template files exist

### Validation

- [ ] `helm lint` passes with zero errors
- [ ] `helm template` renders all 7 resources
- [ ] `kubectl apply --dry-run` validates syntax
- [ ] `helm install --dry-run` simulates deployment

### Functionality

- [ ] Backend deployment has readiness probe
- [ ] Backend deployment has liveness probe
- [ ] Frontend deployment has probes
- [ ] Resources are configurable
- [ ] Secrets are injected via secretKeyRef
- [ ] Frontend can reach backend via service name

### AI Tools Documentation

- [ ] kubectl-ai usage documented (or fallback noted)
- [ ] Chart README includes installation instructions

---

## Complexity Tracking

> No violations requiring justification.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |

---

## Next Steps

After completing this plan:

1. Run `/sp.tasks` to generate actionable tasks from this plan
2. Execute tasks sequentially per spec-driven workflow
3. Document all kubectl-ai interactions for hackathon demonstration
4. Proceed to Chunk C: Minikube Cluster Setup after chart validated
5. Then Chunk D: Helm Deployment to deploy the chart
