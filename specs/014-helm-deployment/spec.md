# Feature Specification: Helm Deployment & Service Configuration

**Feature Branch**: `014-helm-deployment`
**Created**: 2026-01-31
**Status**: Draft
**Input**: User description: "Chunk D: Deployment & Service Configuration - Deploy Helm chart on Minikube and expose services"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Deploy Application to Kubernetes (Priority: P1)

As a developer, I want to deploy the complete Todo AI Chatbot application to my local Minikube cluster using a single Helm install command so that I can verify the containerized application works in a Kubernetes environment.

**Why this priority**: This is the core value proposition - without successful deployment, no other functionality can be verified. All other stories depend on this being successful.

**Independent Test**: Can be fully tested by running `helm install` and verifying both pods reach `Running` state with `1/1` ready containers.

**Acceptance Scenarios**:

1. **Given** a running Minikube cluster with Docker images built, **When** I run `helm install todo-chatbot ./helm/todo-chatbot -n todo-app`, **Then** the installation completes without errors and both backend and frontend deployments are created.

2. **Given** Helm chart is installed, **When** I run `kubectl get pods -n todo-app`, **Then** I see both `todo-backend-*` and `todo-frontend-*` pods in `Running` state within 60 seconds.

3. **Given** pods are running, **When** I check pod events with `kubectl describe pod`, **Then** there are no warning events related to image pulls, probe failures, or resource constraints.

---

### User Story 2 - Inject Secrets for Sensitive Configuration (Priority: P1)

As a developer, I want to securely inject API keys and database credentials into my application using Kubernetes Secrets so that sensitive data is never hardcoded in configuration files or images.

**Why this priority**: Security is non-negotiable. Without proper secrets management, the application cannot connect to external services (Gemini API, Neon PostgreSQL).

**Independent Test**: Can be tested by creating secrets via kubectl, deploying, and verifying environment variables are populated in pods.

**Acceptance Scenarios**:

1. **Given** I have my Gemini API key, database URL, and auth secret, **When** I run `kubectl create secret generic todo-secrets --from-literal=...`, **Then** the secret is created in the `todo-app` namespace.

2. **Given** secrets exist in the namespace, **When** the backend pod starts, **Then** environment variables `GEMINI_API_KEY`, `DATABASE_URL`, and `BETTER_AUTH_SECRET` are populated from the secret.

3. **Given** I inspect the Helm templates or manifests, **Then** I see secret references using `secretKeyRef` and no plaintext credentials.

---

### User Story 3 - Access Frontend via Browser (Priority: P2)

As a developer, I want to access the deployed frontend application through my browser so that I can verify the complete user experience works in Kubernetes.

**Why this priority**: User-facing verification is critical but depends on successful deployment (P1). Multiple access methods provide flexibility.

**Independent Test**: Can be tested by running `minikube service` command and loading the URL in a browser.

**Acceptance Scenarios**:

1. **Given** the frontend pod is running, **When** I run `minikube service todo-frontend -n todo-app`, **Then** my default browser opens to the chat UI.

2. **Given** I prefer port-forwarding, **When** I run `kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app`, **Then** I can access the frontend at `http://localhost:3000`.

3. **Given** Ingress is enabled in Minikube, **When** I configure Ingress for the frontend, **Then** I can access the application via `http://todo.local` (with appropriate /etc/hosts entry).

---

### User Story 4 - Verify Application Health (Priority: P2)

As a developer, I want to verify that health probes are working correctly so that Kubernetes can automatically detect and recover from application failures.

**Why this priority**: Health verification ensures production-readiness and self-healing capability. Builds confidence that the deployment is robust.

**Independent Test**: Can be tested by checking probe status in pod descriptions and intentionally triggering probe failures.

**Acceptance Scenarios**:

1. **Given** pods are running, **When** I run `kubectl describe pod <backend-pod> -n todo-app`, **Then** I see successful Liveness and Readiness probe executions.

2. **Given** the backend has a `/health` endpoint, **When** I curl the health endpoint from within the cluster, **Then** I receive a 200 OK response with health status.

3. **Given** pods are healthy, **When** I scale the deployment with `kubectl scale deployment todo-backend --replicas=2`, **Then** new pods become ready and pass health checks.

---

### User Story 5 - Troubleshoot Deployment Issues (Priority: P3)

As a developer, when deployment fails, I want clear diagnostic commands and AI-assisted troubleshooting so that I can quickly identify and resolve issues.

**Why this priority**: Troubleshooting is needed only when things go wrong, making it lower priority than happy-path scenarios. However, it's essential for real-world usage.

**Independent Test**: Can be tested by intentionally creating a failure (bad secret name) and using verification commands to diagnose.

**Acceptance Scenarios**:

1. **Given** a pod is in `CrashLoopBackOff`, **When** I run `kubectl logs <pod-name> -n todo-app`, **Then** I can see the error message explaining the failure.

2. **Given** I have kubectl-ai installed, **When** I run `kubectl-ai "why is the backend pod not starting"`, **Then** I receive a diagnosis with suggested fixes.

3. **Given** a pod fails image pull, **When** I run `kubectl describe pod <pod-name>`, **Then** the Events section shows `ImagePullBackOff` with the specific image reference that failed.

---

### Edge Cases

- What happens when secrets are not created before Helm install? Pods should fail to start with clear "secret not found" error in events.
- What happens when Minikube doesn't have enough resources? Pods should enter `Pending` state with resource constraint warnings.
- What happens when frontend cannot reach backend service? Frontend should display connection error to user.
- What happens when helm install is run twice? Helm should report "release already exists" error with guidance.
- What happens when namespace doesn't exist? Helm should create it or report clear error if `--create-namespace` not used.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Operator MUST be able to install the complete application with a single `helm install` command
- **FR-002**: System MUST use Kubernetes Secrets for all sensitive configuration (API keys, database URLs, auth secrets)
- **FR-003**: System MUST NOT expose secrets in pod specifications, ConfigMaps, or Helm values files
- **FR-004**: Operator MUST be able to access the frontend via at least two methods: port-forward and minikube service
- **FR-005**: All pods MUST include readiness probes that verify the application can serve traffic
- **FR-006**: All pods MUST include liveness probes that detect application hangs
- **FR-007**: Operator MUST be able to verify deployment health using standard kubectl commands
- **FR-008**: Helm chart MUST be idempotent - repeated installs should produce consistent results
- **FR-009**: System MUST provide clear error messages when deployment prerequisites are not met
- **FR-010**: Backend pod MUST receive `GEMINI_API_KEY`, `DATABASE_URL`, and `BETTER_AUTH_SECRET` from secrets
- **FR-011**: Frontend pod MUST receive `NEXT_PUBLIC_API_URL` pointing to the backend service
- **FR-012**: Operator MUST be able to uninstall cleanly with `helm uninstall`

### Key Entities

- **Helm Release**: Represents a deployed instance of the todo-chatbot chart; includes backend and frontend deployments, services, configmaps, and secret references
- **Kubernetes Secret**: Stores sensitive configuration (`todo-secrets`); contains API keys and database credentials
- **Kubernetes Service**: Exposes pods for network access; frontend uses NodePort for external access, backend uses ClusterIP for internal communication
- **Health Probe**: Configuration for readiness and liveness checks; uses HTTP endpoints to verify application health

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Application deploys successfully with a single Helm command in under 2 minutes (excluding image build time)
- **SC-002**: Both pods reach `Running` state with `1/1` ready containers within 60 seconds of deployment
- **SC-003**: All health probes pass within the configured initial delay periods (30s backend, 20s frontend)
- **SC-004**: Frontend is accessible via browser within 30 seconds of pods becoming ready
- **SC-005**: Zero secrets are visible in plaintext in any Kubernetes manifest, Helm template, or pod specification
- **SC-006**: Deployment can be repeated (uninstall + reinstall) without manual cleanup steps
- **SC-007**: At least 2 access methods work correctly (port-forward and minikube service)
- **SC-008**: Troubleshooting commands (logs, describe, events) provide actionable diagnostic information

## Deployment Commands Reference

### Helm Install Command

```bash
# Full deployment command
helm install todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --create-namespace \
  --wait \
  --timeout 5m

# With custom values
helm install todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --create-namespace \
  -f ./helm/todo-chatbot/values-local.yaml
```

### Secret Creation (kubectl create secret)

```bash
# Create secrets before deployment (required)
kubectl create namespace todo-app

kubectl create secret generic todo-secrets \
  --namespace todo-app \
  --from-literal=GEMINI_API_KEY="your-gemini-api-key" \
  --from-literal=DATABASE_URL="postgresql://user:pass@host/db?sslmode=require" \
  --from-literal=BETTER_AUTH_SECRET="your-32-char-auth-secret"

# Verify secret creation
kubectl get secret todo-secrets -n todo-app -o yaml

# Update existing secret (delete and recreate)
kubectl delete secret todo-secrets -n todo-app
kubectl create secret generic todo-secrets --namespace todo-app ...
```

### Access Methods

```bash
# Method 1: minikube service (recommended for local testing)
minikube service todo-frontend -n todo-app

# Method 2: Port-forward (works on any Kubernetes)
kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app
# Access: http://localhost:3000

# Method 3: Port-forward to backend (for API testing)
kubectl port-forward svc/todo-backend 8000:8000 -n todo-app
# Access: http://localhost:8000/docs

# Method 4: Minikube tunnel (for LoadBalancer services)
minikube tunnel
# Then access via the external IP assigned to services

# Method 5: Ingress (if configured)
# Add to /etc/hosts: <minikube-ip> todo.local
minikube ip  # Get the IP
# Access: http://todo.local
```

### Verification Commands

```bash
# Check deployment status
kubectl get deployments -n todo-app
kubectl get pods -n todo-app -w  # Watch pods come up

# Check services
kubectl get svc -n todo-app

# Detailed pod information
kubectl describe pod -l app=todo-backend -n todo-app
kubectl describe pod -l app=todo-frontend -n todo-app

# Check logs
kubectl logs -l app=todo-backend -n todo-app --tail=50
kubectl logs -l app=todo-frontend -n todo-app --tail=50

# Check events for issues
kubectl get events -n todo-app --sort-by='.lastTimestamp'

# Verify secrets are mounted
kubectl exec -it <backend-pod> -n todo-app -- env | grep -E "(GEMINI|DATABASE|BETTER)"

# Health check endpoints
kubectl exec -it <backend-pod> -n todo-app -- curl -s http://localhost:8000/health

# Helm status
helm status todo-chatbot -n todo-app
helm list -n todo-app

# Uninstall
helm uninstall todo-chatbot -n todo-app
kubectl delete namespace todo-app  # Clean removal
```

### AI-Assisted Troubleshooting Commands

```bash
# Using kubectl-ai for diagnosis
kubectl-ai "show pods not running in todo-app namespace"
kubectl-ai "why is todo-backend pod crashing"
kubectl-ai "get error logs from backend deployment"

# Using kagent for cluster analysis
kagent analyze --namespace todo-app
kagent diagnose deployment/todo-backend -n todo-app
kagent suggest --resource-optimization -n todo-app
```

## Assumptions

- Minikube cluster is already running with Docker driver (from Chunk C: Cluster Setup)
- Docker images (`todo-backend:local`, `todo-frontend:local`) are already built in Minikube's Docker daemon
- Helm chart structure is complete and templated (from Chunk B: Helm Chart Authoring)
- External services (Neon PostgreSQL, Gemini API) are accessible from the cluster
- Operator has valid credentials for all external services
- Minikube has minimum 2 CPUs and 4GB RAM allocated
