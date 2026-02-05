# Phase IV Constitution: Local Kubernetes Deployment of Todo AI Chatbot

<!--
Sync Impact Report:
- Version: 1.0.0 (initial Phase IV constitution)
- Added sections: All sections are new
- Templates requiring updates:
  - Plan template: Compatible (no changes needed)
  - Spec template: Compatible (no changes needed)
  - Tasks template: Compatible (no changes needed)
- Follow-up TODOs: None
-->

## 1. Project Objective & Scope

Deploy the Phase III Todo AI Chatbot as a **cloud-native application** on local Kubernetes using Minikube. This phase focuses on containerization, orchestration, and AI-assisted DevOps tooling.

### In Scope
- Containerize backend (FastAPI) and frontend (Next.js chat UI) using Docker
- Create Helm charts for Kubernetes deployment
- Deploy and verify on local Minikube cluster
- Use AI-assisted DevOps tools: Docker AI Agent (Gordon), kubectl-ai, kagent
- Maintain stateless architecture (state in Neon PostgreSQL)
- Include production-ready configs: probes, resource limits, secrets management

### Out of Scope
- Cloud provider deployment (AWS EKS, GKE, AKS) - local Minikube only
- CI/CD pipeline automation (manual deployment for hackathon)
- Horizontal Pod Autoscaler tuning (basic HPA awareness only)
- Service mesh (Istio/Linkerd) - not required for local demo
- Persistent volume claims (external Neon DB handles persistence)

### Phase Transition from Phase III
- **Preserved**: All Phase III functionality (Gemini chatbot, task management, auth)
- **New**: Container images, Helm charts, Kubernetes manifests, AI DevOps tooling
- **Evolution**: Local development → Containerized local Kubernetes deployment

**Rationale**: Kubernetes deployment demonstrates cloud-native skills essential for production readiness while maintaining zero-cost local learning environment.

## 2. Core Principles & Constraints

### I. Spec-Driven Development Only

All development MUST be driven by specifications. No manual coding outside the spec → plan → tasks → implementation workflow. Every artifact (Dockerfile, Helm chart, kubectl command) MUST be generated from specs and refined iteratively.

**Rationale**: Ensures reproducibility, prevents configuration drift, and maintains full traceability from requirements to deployment artifacts.

### II. AI-Assisted DevOps First

PREFER AI-assisted tools for all DevOps operations:
- **Docker operations**: Use Docker AI Agent (Gordon) when available
- **Kubernetes commands**: Use kubectl-ai for intelligent command generation
- **Cluster troubleshooting**: Use kagent for diagnosis and optimization
- **Fallback**: Standard CLI tools when AI tools unavailable

**Rationale**: Demonstrates modern AIOps practices and accelerates learning through intelligent assistance.

### III. Stateless Container Design

All containers MUST be stateless. No data persistence within pods. All state MUST reside in external Neon PostgreSQL. Container restarts MUST NOT lose any user data.

**Rationale**: Stateless containers enable horizontal scaling, rolling updates, and resilient deployments.

### IV. Security Through Kubernetes Secrets

All sensitive configuration MUST use Kubernetes Secrets:
- `GEMINI_API_KEY` - AI model access
- `DATABASE_URL` - Database connection string
- `BETTER_AUTH_SECRET` - JWT signing secret

NEVER hardcode secrets in Dockerfiles, Helm values, or source code.

**Rationale**: Kubernetes-native secret management provides secure, auditable credential handling.

### V. Resource-Efficient Local Deployment

All deployments MUST respect Minikube resource constraints:
- Memory requests/limits appropriate for local machine
- CPU requests/limits tuned for development workloads
- Single replica default (scalable for testing)

**Rationale**: Local Minikube has limited resources; efficient usage enables smooth development experience.

### VI. Production-Ready Configuration

All Kubernetes manifests MUST include:
- **Readiness probes**: Verify container can serve traffic
- **Liveness probes**: Detect and recover from hangs
- **Resource requests/limits**: Prevent resource starvation
- **ConfigMaps**: Non-sensitive configuration
- **Secrets**: Sensitive credentials

**Rationale**: Production-ready configs from the start reduce deployment surprises.

### VII. Iterative Refinement via AI Tools

When deployments fail:
1. Use kagent/kubectl-ai to diagnose issues
2. Refine specs based on diagnosis
3. Regenerate artifacts from updated specs
4. Repeat until successful deployment

**Rationale**: AI-assisted troubleshooting accelerates debugging and builds operational expertise.

## 3. Technology Stack

### Container Runtime
- **Docker Desktop** with Kubernetes integration
- **Minikube** for local Kubernetes cluster (driver: docker)

### AI DevOps Tools
| Tool | Purpose | Fallback |
|------|---------|----------|
| **Docker AI Agent (Gordon)** | Intelligent Dockerfile generation, image optimization | Standard multi-stage Dockerfile |
| **kubectl-ai** | Natural language to kubectl commands | Standard kubectl CLI |
| **kagent** | Cluster health analysis, troubleshooting | kubectl describe/logs |

### Orchestration
- **Helm 3.x** for templated Kubernetes deployments
- **kubectl** for direct cluster interaction

### Container Images
- **Backend**: Python 3.11-slim base (FastAPI + Gemini SDK)
- **Frontend**: Node 20-alpine base (Next.js production build)

### External Dependencies
- **Neon PostgreSQL**: Cloud database (no local DB needed)
- **Gemini API**: AI model endpoint (free tier)

### Environment Variables
```
# Backend
GEMINI_API_KEY=<from-secret>
DATABASE_URL=<from-secret>
BETTER_AUTH_SECRET=<from-secret>

# Frontend
NEXT_PUBLIC_API_URL=http://<backend-service>:8000
```

## 4. Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                        LOCAL MACHINE                                 │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │                    MINIKUBE CLUSTER                            │  │
│  │                                                                 │  │
│  │  ┌─────────────┐     ┌─────────────────────────────────────┐  │  │
│  │  │  Ingress    │     │         Namespace: todo-app          │  │  │
│  │  │  Controller │     │                                       │  │  │
│  │  └──────┬──────┘     │  ┌─────────────┐  ┌─────────────┐   │  │  │
│  │         │            │  │  Frontend   │  │   Backend   │   │  │  │
│  │         │            │  │  Service    │  │   Service   │   │  │  │
│  │         │            │  │  (NodePort) │  │  (ClusterIP)│   │  │  │
│  │         ▼            │  └──────┬──────┘  └──────┬──────┘   │  │  │
│  │    ┌─────────┐       │         │                │          │  │  │
│  │    │ Browser │───────┼─────────▼                ▼          │  │  │
│  │    │ :30080  │       │  ┌─────────────┐  ┌─────────────┐   │  │  │
│  │    └─────────┘       │  │  Frontend   │  │   Backend   │   │  │  │
│  │                      │  │    Pod      │──▶    Pod      │   │  │  │
│  │                      │  │ (Next.js)   │  │  (FastAPI)  │   │  │  │
│  │                      │  └─────────────┘  └──────┬──────┘   │  │  │
│  │                      │                          │          │  │  │
│  │                      │  ┌─────────────┐  ┌─────────────┐   │  │  │
│  │                      │  │  ConfigMap  │  │   Secret    │   │  │  │
│  │                      │  │ (non-sens.) │  │ (API keys)  │   │  │  │
│  │                      │  └─────────────┘  └─────────────┘   │  │  │
│  │                      └───────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────┘  │
│                                    │                                 │
└────────────────────────────────────┼─────────────────────────────────┘
                                     │ HTTPS
                                     ▼
                    ┌─────────────────────────────────┐
                    │      EXTERNAL SERVICES          │
                    │                                 │
                    │  ┌───────────┐  ┌───────────┐  │
                    │  │   Neon    │  │  Gemini   │  │
                    │  │ PostgreSQL│  │    API    │  │
                    │  │  (Cloud)  │  │  (Google) │  │
                    │  └───────────┘  └───────────┘  │
                    └─────────────────────────────────┘
```

### Request Flow
1. User accesses frontend via `minikube service` or NodePort
2. Frontend pod serves Next.js chat UI
3. Chat requests route to backend service (ClusterIP)
4. Backend pod processes with Gemini API
5. Task operations persist to Neon PostgreSQL
6. Response returns through the chain

## 5. Key Components & Deliverables

### 5.1 Dockerfiles

#### Backend Dockerfile (`backend/Dockerfile`)
```dockerfile
# Multi-stage build for optimized image
FROM python:3.11-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.11-slim AS runtime
WORKDIR /app
COPY --from=builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY . .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

#### Frontend Dockerfile (`frontend/Dockerfile`)
```dockerfile
# Multi-stage build for Next.js
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:20-alpine AS runtime
WORKDIR /app
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public
EXPOSE 3000
CMD ["node", "server.js"]
```

### 5.2 Helm Chart Structure

```
helm/
└── todo-chatbot/
    ├── Chart.yaml              # Chart metadata
    ├── values.yaml             # Default configuration values
    ├── templates/
    │   ├── _helpers.tpl        # Template helpers
    │   ├── namespace.yaml      # Namespace definition
    │   ├── configmap.yaml      # Non-sensitive config
    │   ├── secret.yaml         # Sensitive credentials
    │   ├── backend-deployment.yaml
    │   ├── backend-service.yaml
    │   ├── frontend-deployment.yaml
    │   ├── frontend-service.yaml
    │   └── ingress.yaml        # Optional ingress
    └── .helmignore
```

### 5.3 Minikube Setup & Deployment Commands

```bash
# 1. Start Minikube with adequate resources
minikube start --cpus=2 --memory=4096 --driver=docker

# 2. Enable required addons
minikube addons enable ingress
minikube addons enable metrics-server

# 3. Build images in Minikube's Docker daemon
eval $(minikube docker-env)
docker build -t todo-backend:local ./backend
docker build -t todo-frontend:local ./frontend

# 4. Create namespace and secrets
kubectl create namespace todo-app
kubectl create secret generic todo-secrets \
  --from-literal=GEMINI_API_KEY=<key> \
  --from-literal=DATABASE_URL=<url> \
  --from-literal=BETTER_AUTH_SECRET=<secret> \
  -n todo-app

# 5. Deploy with Helm
helm install todo-chatbot ./helm/todo-chatbot -n todo-app

# 6. Access the application
minikube service todo-frontend -n todo-app
```

### 5.4 AI Tools Usage Examples

#### Docker AI Agent (Gordon)
```bash
# Generate optimized Dockerfile
docker ai "Create a production Dockerfile for FastAPI app with multi-stage build"

# Analyze image for optimization
docker ai "Analyze todo-backend:local image and suggest optimizations"
```

#### kubectl-ai
```bash
# Natural language to kubectl
kubectl-ai "show me pods that are not running in todo-app namespace"
kubectl-ai "get logs from backend pod showing errors"
kubectl-ai "scale backend deployment to 2 replicas"
```

#### kagent
```bash
# Cluster health analysis
kagent analyze --namespace todo-app

# Troubleshoot failing pod
kagent diagnose pod/todo-backend-xxx -n todo-app

# Resource optimization suggestions
kagent optimize --namespace todo-app
```

## 6. Important Skills Demonstrated

### Skill 1: AI-Assisted Containerization
- Use Docker AI Agent (Gordon) for intelligent Dockerfile generation
- Multi-stage builds for optimized image sizes
- Security scanning and vulnerability remediation
- Layer caching optimization for faster builds

### Skill 2: Helm Chart Authoring & Templating
- Parameterized deployments via `values.yaml`
- Template functions for DRY configurations
- Environment-specific overrides (dev/prod)
- Dependency management between services

### Skill 3: AI-Driven Kubernetes Troubleshooting
- kubectl-ai for natural language cluster interaction
- kagent for automated diagnosis and recommendations
- Log analysis and error pattern recognition
- Performance bottleneck identification

### Skill 4: Local Cluster Management (Minikube)
- Resource allocation tuning for development machines
- Addon management (ingress, metrics-server)
- Docker driver configuration for WSL2/Mac/Linux
- Service exposure strategies (NodePort, minikube tunnel)

### Skill 5: Cloud-Native Best Practices & AIOps Mindset
- Health probes (readiness/liveness) for self-healing
- Resource requests/limits for fair scheduling
- Secrets management via Kubernetes native resources
- Observability-ready configuration (future Prometheus/Grafana)

## 7. Non-Functional Requirements

### Resource Efficiency
- Backend pod: 256Mi-512Mi memory, 250m-500m CPU
- Frontend pod: 128Mi-256Mi memory, 100m-250m CPU
- Total cluster: Fits within 4GB RAM Minikube default

### Debugging Experience
- Structured logging in JSON format
- Log aggregation ready (future ELK/Loki)
- kubectl-ai/kagent integration for intelligent debugging
- Clear error messages with troubleshooting hints

### Stateless Pod Guarantee
- No PersistentVolumeClaims required
- All state in external Neon PostgreSQL
- Pod recreation MUST NOT affect user data
- Horizontal scaling ready (add replicas safely)

### Error Handling
- Graceful degradation on Gemini API failures
- Database connection retry logic
- User-friendly error responses in chat
- Health endpoints for probe verification

### Startup Time
- Backend ready within 30 seconds
- Frontend ready within 20 seconds
- Initial probe delay configured accordingly

## 8. Success Criteria

### Deployment Verification
- [ ] Minikube cluster running with required addons
- [ ] Both pods in `Running` state with `1/1` ready
- [ ] All probes passing (readiness + liveness)
- [ ] Services correctly routing traffic

### Functional Verification
- [ ] Frontend accessible via browser (minikube service)
- [ ] Chat UI loads and accepts user input
- [ ] Backend processes chat requests via Gemini
- [ ] Tasks created via chat appear in Neon DB
- [ ] Tasks listed/completed/deleted via chat work correctly

### AI Tools Verification
- [ ] At least one Dockerfile generated/optimized with Gordon (or documented fallback)
- [ ] At least 3 kubectl-ai commands used during deployment
- [ ] kagent used for cluster health check or troubleshooting
- [ ] AI tool usage documented with screenshots/logs in README

### Documentation Verification
- [ ] README includes complete setup instructions
- [ ] Troubleshooting section with common issues
- [ ] AI tools usage examples documented
- [ ] Architecture diagram included

## Project Structure

```
/
├── console/                    # Phase I: Console app (preserved)
├── frontend/
│   ├── Dockerfile              # Frontend container definition
│   ├── .dockerignore
│   └── [Phase III source]
├── backend/
│   ├── Dockerfile              # Backend container definition
│   ├── .dockerignore
│   └── [Phase III source]
├── helm/
│   └── todo-chatbot/           # Helm chart
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── specs/
│   ├── phase1/
│   ├── phase2/
│   ├── phase3/
│   └── phase4/
│       ├── constitution.md     # This file
│       └── [Phase IV specifications]
├── history/
│   ├── prompts/
│   └── adr/
├── .specify/
├── README.md                   # Updated with K8s deployment instructions
└── CLAUDE.md
```

## Governance

### Constitution Authority
This Phase IV constitution supersedes all other development practices for Phase IV work. All specifications, plans, tasks, and implementations MUST comply with these principles. When conflicts arise with Phase III constitution for deployment-related decisions, this document takes precedence.

### Amendment Process
Amendments to this constitution require:
1. Documented justification for the change
2. User approval of the proposed amendment
3. Version increment following semantic versioning:
   - **MAJOR**: Breaking changes to deployment principles
   - **MINOR**: Addition of new deployment requirements
   - **PATCH**: Clarifications, wording improvements
4. Update to all dependent templates and documentation

### Compliance and Review
- All deployment artifacts MUST verify compliance with constitutional principles
- AI tool usage MUST be documented for learning purposes
- Security requirements (secrets management) are non-negotiable
- Resource limits MUST be validated through testing

**Version**: 1.0.0 | **Ratified**: 2026-01-30 | **Last Amended**: 2026-01-30
