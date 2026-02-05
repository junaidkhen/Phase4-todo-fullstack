# Feature Specification: Helm Chart Authoring (Chunk B)

**Feature Branch**: `012-helm-chart-authoring`
**Created**: 2026-01-30
**Status**: Draft
**Phase**: IV (Local Kubernetes Deployment)
**Input**: Create Helm charts for deploying backend and frontend on Kubernetes with configurable replicas, services, secrets, and probes.

## Overview

This specification defines the Helm chart structure for deploying the Todo AI Chatbot on Kubernetes. The chart will package both backend and frontend deployments with production-ready configurations including health probes, resource limits, and secure secret management.

## User Scenarios & Testing

### User Story 1 - Deploy Application with Helm (Priority: P1)

A DevOps engineer needs to deploy the complete Todo Chatbot application to a Kubernetes cluster using a single Helm command, with all configurations managed through values files.

**Why this priority**: Helm deployment is the primary delivery mechanism for Kubernetes. Without a working Helm chart, the application cannot be deployed to the cluster.

**Independent Test**: Can be fully tested by running `helm install` on a Minikube cluster and verifying pods are running.

**Acceptance Scenarios**:

1. **Given** Helm is installed and cluster is accessible, **When** `helm install todo-chatbot ./helm/todo-chatbot` is executed, **Then** all Kubernetes resources are created (namespace, deployments, services, secrets, configmaps).

2. **Given** the Helm chart exists, **When** `helm lint ./helm/todo-chatbot` is executed, **Then** no errors are reported and the chart passes validation.

3. **Given** the Helm chart exists, **When** `helm template ./helm/todo-chatbot` is executed, **Then** valid Kubernetes YAML is rendered for all resources.

4. **Given** a deployed release, **When** `helm upgrade todo-chatbot ./helm/todo-chatbot --set backend.replicas=2` is executed, **Then** the backend scales to 2 replicas without downtime.

---

### User Story 2 - Configure Secrets Securely (Priority: P1)

A DevOps engineer needs to provide sensitive credentials (API keys, database URLs) through Kubernetes Secrets, not hardcoded in values or manifests.

**Why this priority**: Security is non-negotiable. Secrets must never be exposed in source control or container images.

**Independent Test**: Can verify by inspecting rendered templates and confirming secrets are referenced, not embedded.

**Acceptance Scenarios**:

1. **Given** secrets are defined in values.yaml, **When** templates are rendered, **Then** a Kubernetes Secret resource is created with base64-encoded values.

2. **Given** deployments reference secrets, **When** pods start, **Then** environment variables are populated from the Secret (not hardcoded).

3. **Given** a values override file with custom secrets, **When** `helm install -f custom-values.yaml` is executed, **Then** the custom secrets are used instead of defaults.

---

### User Story 3 - Health Monitoring with Probes (Priority: P1)

A DevOps engineer needs Kubernetes to automatically detect unhealthy pods and restart them, using readiness and liveness probes.

**Why this priority**: Self-healing is a core Kubernetes capability. Without probes, failed pods remain in the cluster serving broken responses.

**Independent Test**: Can verify by deploying and checking pod status shows probes configured.

**Acceptance Scenarios**:

1. **Given** backend deployment has probes configured, **When** the pod starts, **Then** Kubernetes waits for readiness probe to pass before routing traffic.

2. **Given** the backend health endpoint fails, **When** liveness probe fails 3 times, **Then** Kubernetes restarts the pod automatically.

3. **Given** frontend deployment has probes configured, **When** the container starts, **Then** readiness probe checks the root URL responds with 200.

---

### User Story 4 - Resource Management (Priority: P2)

A DevOps engineer needs to set resource requests and limits to ensure fair scheduling and prevent resource starvation on the Minikube cluster.

**Why this priority**: Resource limits prevent runaway containers from consuming all cluster resources, but the application works without them (just less reliably).

**Independent Test**: Can verify by checking pod descriptions show resource specs.

**Acceptance Scenarios**:

1. **Given** resource limits are defined in values.yaml, **When** pods are created, **Then** each container has memory and CPU requests/limits set.

2. **Given** a pod exceeds memory limits, **When** OOM occurs, **Then** the pod is killed and restarted (not left in broken state).

3. **Given** values override for resources, **When** `helm install --set backend.resources.limits.memory=1Gi` is executed, **Then** the new limit is applied.

---

### User Story 5 - Service Exposure (Priority: P2)

A DevOps engineer needs to expose the frontend externally (NodePort for Minikube) while keeping the backend internal (ClusterIP).

**Why this priority**: Proper service types enable secure architecture - backend is internal-only, frontend is the only public entry point.

**Independent Test**: Can verify by checking service types and accessing frontend via `minikube service`.

**Acceptance Scenarios**:

1. **Given** backend service type is ClusterIP, **When** service is created, **Then** it is only accessible within the cluster (not externally).

2. **Given** frontend service type is NodePort, **When** service is created, **Then** it is accessible via `minikube service todo-frontend`.

3. **Given** values override for service type, **When** `--set frontend.service.type=LoadBalancer` is used, **Then** the service type changes accordingly.

---

### Edge Cases

- What happens when required secrets are not provided? → Helm install should fail with clear error message
- What happens when image pull fails? → Pod should show ImagePullBackOff status (not crash loop)
- What happens when probes have wrong paths configured? → Pod remains in not-ready state (graceful failure)
- What happens when resource limits are too low? → Pod gets OOMKilled with clear events
- What happens when namespace already exists? → Helm should handle gracefully (not error)

## Requirements

### Functional Requirements

#### Chart Structure Requirements

- **FR-001**: Chart MUST follow standard Helm 3 directory structure with Chart.yaml, values.yaml, and templates/
- **FR-002**: Chart MUST include a .helmignore file excluding unnecessary files from packaging
- **FR-003**: Chart MUST include a templates/_helpers.tpl file with reusable template functions
- **FR-004**: Chart MUST include NOTES.txt for post-install instructions

#### Deployment Requirements

- **FR-005**: Backend deployment MUST be configurable with replica count (default: 1)
- **FR-006**: Frontend deployment MUST be configurable with replica count (default: 1)
- **FR-007**: Both deployments MUST use container images from values (imagePullPolicy: IfNotPresent for local)
- **FR-008**: Both deployments MUST include pod labels for service selection

#### Service Requirements

- **FR-009**: Backend service MUST use ClusterIP type (internal-only access)
- **FR-010**: Frontend service MUST use NodePort type by default (external access for Minikube)
- **FR-011**: Service types MUST be overridable via values.yaml
- **FR-012**: Services MUST use proper port mappings (backend: 8000, frontend: 3000)

#### Secret & ConfigMap Requirements

- **FR-013**: Chart MUST create a Secret resource for sensitive values (GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET)
- **FR-014**: Chart MUST create a ConfigMap for non-sensitive configuration
- **FR-015**: Deployments MUST reference secrets via envFrom or env with secretKeyRef
- **FR-016**: Secret values MUST be configurable via values.yaml (with placeholder defaults)

#### Probe Requirements

- **FR-017**: Backend deployment MUST include readinessProbe on /health endpoint
- **FR-018**: Backend deployment MUST include livenessProbe on /health endpoint
- **FR-019**: Frontend deployment MUST include readinessProbe on / endpoint
- **FR-020**: Frontend deployment MUST include livenessProbe on / endpoint
- **FR-021**: Probe configurations (initialDelaySeconds, periodSeconds, failureThreshold) MUST be configurable

#### Resource Requirements

- **FR-022**: Backend deployment MUST include resource requests (cpu: 250m, memory: 256Mi default)
- **FR-023**: Backend deployment MUST include resource limits (cpu: 500m, memory: 512Mi default)
- **FR-024**: Frontend deployment MUST include resource requests (cpu: 100m, memory: 128Mi default)
- **FR-025**: Frontend deployment MUST include resource limits (cpu: 250m, memory: 256Mi default)
- **FR-026**: All resource values MUST be overridable via values.yaml

#### AI-Assisted Tooling Requirements

- **FR-027**: kubectl-ai SHOULD be used to assist with Helm template generation when available
- **FR-028**: AI-assisted interactions MUST be documented in README for learning purposes

### Key Entities

- **Helm Chart**: Package containing all Kubernetes manifests and configuration
- **Deployment**: Kubernetes workload running backend/frontend pods
- **Service**: Network endpoint exposing deployments
- **Secret**: Encrypted storage for sensitive credentials
- **ConfigMap**: Storage for non-sensitive configuration
- **Probes**: Health check configurations for self-healing

## Success Criteria

### Measurable Outcomes

- **SC-001**: `helm lint` passes with zero errors and zero warnings
- **SC-002**: `helm template` renders valid Kubernetes YAML for all 6+ resources
- **SC-003**: `helm install` completes successfully within 2 minutes on Minikube
- **SC-004**: All pods reach Running state with 1/1 Ready within 60 seconds of install
- **SC-005**: Backend health probe passes within 30 seconds of pod creation
- **SC-006**: Frontend is accessible via `minikube service` within 60 seconds of install
- **SC-007**: Secret values are correctly injected as environment variables in pods
- **SC-008**: Replica scaling works without downtime (verified by `helm upgrade`)
- **SC-009**: Resource limits are enforced (verified by `kubectl describe pod`)
- **SC-010**: Chat functionality works end-to-end after Helm deployment

## Assumptions

1. Helm 3.x is installed on the development machine
2. kubectl is configured to access the Minikube cluster
3. Docker images (todo-backend:local, todo-frontend:local) are built and available in Minikube's Docker daemon
4. Minikube is running with sufficient resources (2 CPUs, 4GB RAM minimum)
5. kubectl-ai may or may not be available - manual chart creation is the fallback

## Dependencies

- Chunk A (Docker Containerization) must be complete - images must exist
- Minikube cluster must be running
- Helm 3.x CLI installed
- Optional: kubectl-ai for AI-assisted template generation

## Out of Scope

- Ingress controller configuration (NodePort is sufficient for local)
- TLS/SSL certificate management
- Horizontal Pod Autoscaler (manual scaling only)
- Persistent Volume Claims (external database handles persistence)
- Multi-environment values files (single local environment)
- Helm repository publishing

## Technical Notes

### Chart Structure

```
helm/
└── todo-chatbot/
    ├── .helmignore
    ├── Chart.yaml
    ├── values.yaml
    ├── templates/
    │   ├── NOTES.txt
    │   ├── _helpers.tpl
    │   ├── namespace.yaml
    │   ├── configmap.yaml
    │   ├── secret.yaml
    │   ├── backend-deployment.yaml
    │   ├── backend-service.yaml
    │   ├── frontend-deployment.yaml
    │   └── frontend-service.yaml
    └── README.md
```

### Chart.yaml Example

```yaml
apiVersion: v2
name: todo-chatbot
description: AI-powered Todo Chatbot with FastAPI backend and Next.js frontend
type: application
version: 0.1.0
appVersion: "1.0.0"
```

### values.yaml Defaults

```yaml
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
      initialDelaySeconds: 10
      periodSeconds: 5
    liveness:
      path: /health
      initialDelaySeconds: 15
      periodSeconds: 10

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

secrets:
  geminiApiKey: "REPLACE_ME"
  databaseUrl: "REPLACE_ME"
  betterAuthSecret: "REPLACE_ME"

config:
  backendUrl: "http://todo-backend:8000"
```

### kubectl-ai Commands (When Available)

```bash
# Generate deployment template
kubectl-ai "create a deployment YAML for FastAPI backend with readiness probe on /health"

# Generate service template
kubectl-ai "create a NodePort service for frontend on port 3000"

# Validate rendered templates
kubectl-ai "check if this deployment YAML follows best practices"
```
