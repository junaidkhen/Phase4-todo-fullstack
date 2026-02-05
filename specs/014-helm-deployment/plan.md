# Chunk D Implementation Plan: Deployment & Service Configuration

**Branch**: `014-helm-deployment` | **Date**: 2026-01-31 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/014-helm-deployment/spec.md`
**Phase**: IV (Local Kubernetes Deployment)
**Skill Demonstrated**: 5. Cloud-Native Best Practices & AIOps Mindset

## Summary

Deploy the Todo AI Chatbot application to the local Minikube cluster using Helm charts, with proper secrets management, service exposure, health probe verification, and cloud-native best practices. This plan covers the complete deployment lifecycle including secrets creation, Helm install/upgrade, service access, and verification using AI-assisted tools (kubectl-ai, kagent).

## Technical Context

**Language/Version**: Helm 3.x, kubectl 1.28+, YAML manifests
**Primary Dependencies**: Helm CLI, kubectl, Minikube cluster (from Chunk C), Docker images (from Chunk A)
**Storage**: External Neon PostgreSQL (stateless pods, no PVCs)
**Testing**: kubectl commands, health endpoint checks, browser verification
**Target Platform**: Minikube (Docker driver) on WSL2/Linux/macOS
**Project Type**: Infrastructure/Deployment
**Performance Goals**: Pods ready within 60s, deployment under 2 minutes
**Constraints**: 4GB RAM Minikube, 2 CPUs, local images (imagePullPolicy: IfNotPresent)
**Scale/Scope**: Single replica per deployment, 2 services (frontend NodePort, backend ClusterIP)

## Constitution Check (Phase IV)

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Requirement | Compliance | Evidence |
|-----------|-------------|------------|----------|
| **I. Spec-Driven Development** | All artifacts from specs | ✅ PASS | Following 014-helm-deployment spec |
| **II. AI-Assisted DevOps First** | Prefer AI tools | ✅ PASS | kubectl-ai for commands, kagent for diagnosis |
| **III. Stateless Container Design** | No data in pods | ✅ PASS | External Neon PostgreSQL, no PVCs |
| **IV. Security Through K8s Secrets** | Secrets via K8s | ✅ PASS | `todo-secrets` with GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET |
| **V. Resource-Efficient Local** | Respect Minikube limits | ✅ PASS | Backend: 256-512Mi, Frontend: 128-256Mi |
| **VI. Production-Ready Config** | Probes, limits | ✅ PASS | Readiness + Liveness probes, resource requests/limits |
| **VII. Iterative Refinement via AI** | AI-assisted troubleshooting | ✅ PASS | kagent/kubectl-ai for diagnosis |

**Gate Status**: ✅ PASSED - All 7 principles satisfied.

## Project Structure

### Documentation (this feature)

```text
specs/014-helm-deployment/
├── spec.md              # Feature specification (exists)
├── plan.md              # This file
├── research.md          # Phase 0: Best practices research
├── checklists/          # Verification checklists (exists)
└── tasks.md             # Phase 2 output (/sp.tasks command)
```

### Source Code (repository root)

```text
# Deployment artifacts
helm/
└── todo-chatbot/               # Helm chart (from Chunk B)
    ├── Chart.yaml
    ├── values.yaml
    ├── values-local.yaml       # Local overrides
    └── templates/
        ├── _helpers.tpl
        ├── namespace.yaml
        ├── configmap.yaml
        ├── secret.yaml         # Secret references (not values!)
        ├── backend-deployment.yaml
        ├── backend-service.yaml
        ├── frontend-deployment.yaml
        ├── frontend-service.yaml
        └── ingress.yaml        # Optional

scripts/
└── deploy/
    ├── create-secrets.sh       # Secret creation helper
    ├── deploy.sh               # Full deployment script
    └── verify.sh               # Verification script
```

**Structure Decision**: DevOps/Infrastructure deployment - leveraging Helm chart from Chunk B, adding deployment scripts and verification procedures.

---

# Phase 0: Prerequisites & Research

## 0.1 Prerequisites Verification

Before deployment, verify:

| Prerequisite | Verification Command | Expected Result |
|--------------|---------------------|-----------------|
| Minikube running | `minikube status` | host: Running, kubelet: Running |
| kubectl configured | `kubectl get nodes` | minikube node Ready |
| Docker images built | `docker images \| grep todo` | todo-backend:local, todo-frontend:local |
| Helm installed | `helm version` | v3.x.x |
| Addons enabled | `minikube addons list \| grep enabled` | ingress, metrics-server enabled |

## 0.2 Environment Variables Required

| Variable | Source | Description |
|----------|--------|-------------|
| `GEMINI_API_KEY` | Google AI Studio | API key for Gemini model access |
| `DATABASE_URL` | Neon Dashboard | PostgreSQL connection string with SSL |
| `BETTER_AUTH_SECRET` | Generated | 32+ character secret for JWT signing |

## 0.3 Best Practices Research

### Cloud-Native Best Practices Applied (Skill 5)

| Practice | Implementation | Rationale |
|----------|----------------|-----------|
| **Health Probes** | Readiness + Liveness on all deployments | Self-healing, traffic routing |
| **Resource Limits** | requests/limits for CPU and memory | Fair scheduling, OOM prevention |
| **Secrets Management** | K8s Secrets via `secretKeyRef` | Secure credential injection |
| **Labels & Selectors** | Consistent app/component labels | Service discovery, monitoring |
| **Single Responsibility** | Separate frontend/backend deployments | Independent scaling, updates |
| **12-Factor Config** | Environment variables from ConfigMaps/Secrets | Portability, separation of concerns |
| **Graceful Shutdown** | terminationGracePeriodSeconds | Clean connection draining |
| **Rolling Updates** | Default RollingUpdate strategy | Zero-downtime deployments |

---

# Phase 1: Secrets Creation

## Step 1: Create Namespace

**Description**: Create the `todo-app` namespace to isolate our application.

**Actions**:
```bash
# 1.1 Create namespace
kubectl create namespace todo-app

# 1.2 Verify namespace
kubectl get namespace todo-app
# Expected: todo-app   Active   Xs
```

**AI-Assisted Alternative**:
```bash
kubectl-ai "create a namespace called todo-app"
```

---

## Step 2: Create Kubernetes Secrets

**Description**: Create the `todo-secrets` secret with all required credentials.

**Actions**:
```bash
# 2.1 Create secret with literal values
kubectl create secret generic todo-secrets \
  --namespace todo-app \
  --from-literal=GEMINI_API_KEY="your-gemini-api-key-here" \
  --from-literal=DATABASE_URL="postgresql://user:pass@host/db?sslmode=require" \
  --from-literal=BETTER_AUTH_SECRET="your-32-character-secret-here"

# 2.2 Verify secret creation
kubectl get secret todo-secrets -n todo-app
# Expected: todo-secrets   Opaque   3   Xs

# 2.3 Verify secret keys (not values!)
kubectl get secret todo-secrets -n todo-app -o jsonpath='{.data}' | jq 'keys'
# Expected: ["BETTER_AUTH_SECRET", "DATABASE_URL", "GEMINI_API_KEY"]
```

**Security Best Practices**:
- ❌ NEVER echo secrets in terminal history
- ❌ NEVER commit secrets to git
- ✅ Use `--from-file` for secrets from files
- ✅ Delete terminal history after secret creation: `history -c`

**Secret Update Procedure**:
```bash
# Delete and recreate (simplest method)
kubectl delete secret todo-secrets -n todo-app
kubectl create secret generic todo-secrets --namespace todo-app ...

# Or use kubectl edit (for base64 encoded values)
kubectl edit secret todo-secrets -n todo-app
```

---

# Phase 2: Helm Deployment

## Step 3: Verify Helm Chart

**Description**: Validate Helm chart before deployment.

**Actions**:
```bash
# 3.1 Lint the chart
helm lint ./helm/todo-chatbot
# Expected: 1 chart(s) linted, 0 chart(s) failed

# 3.2 Template rendering (dry-run)
helm template todo-chatbot ./helm/todo-chatbot --namespace todo-app

# 3.3 Verify values
cat ./helm/todo-chatbot/values.yaml
```

---

## Step 4: Deploy with Helm Install

**Description**: Install the Helm chart to deploy the application.

**Actions**:
```bash
# 4.1 Full install command with wait
helm install todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --wait \
  --timeout 5m

# 4.2 Expected output:
# NAME: todo-chatbot
# NAMESPACE: todo-app
# STATUS: deployed
# REVISION: 1

# 4.3 Verify release
helm list -n todo-app
# Expected: todo-chatbot   todo-app   1   deployed   ...
```

**AI-Assisted Deployment**:
```bash
kubectl-ai "deploy helm chart from ./helm/todo-chatbot to todo-app namespace"
```

**Helm Upgrade (for updates)**:
```bash
# 4.4 Upgrade with new values
helm upgrade todo-chatbot ./helm/todo-chatbot \
  --namespace todo-app \
  --wait \
  --timeout 5m \
  -f ./helm/todo-chatbot/values-local.yaml

# 4.5 Rollback if needed
helm rollback todo-chatbot 1 -n todo-app
```

---

## Step 5: Verify Pod Status

**Description**: Confirm all pods are running and ready.

**Actions**:
```bash
# 5.1 Watch pods come up
kubectl get pods -n todo-app -w

# 5.2 Expected final state:
# NAME                             READY   STATUS    RESTARTS   AGE
# todo-backend-xxxxxx-xxxxx        1/1     Running   0          60s
# todo-frontend-xxxxxx-xxxxx       1/1     Running   0          60s

# 5.3 Check deployment status
kubectl get deployments -n todo-app
# Expected: READY 1/1 for both

# 5.4 Check services
kubectl get svc -n todo-app
# Expected: todo-backend ClusterIP, todo-frontend NodePort
```

**AI-Assisted Verification**:
```bash
kubectl-ai "show me all pods and their status in todo-app namespace"
kubectl-ai "are all deployments ready in todo-app?"
```

---

# Phase 3: Service Exposure

## Step 6: Access Frontend via Minikube Service

**Description**: Access the deployed frontend through the browser.

**Actions**:
```bash
# 6.1 Open frontend in browser (recommended)
minikube service todo-frontend -n todo-app

# 6.2 Get URL without opening browser
minikube service todo-frontend -n todo-app --url
# Expected: http://192.168.49.2:30080 (port varies)

# 6.3 List all service URLs
minikube service list -n todo-app
```

---

## Step 7: Port-Forward Alternative

**Description**: Use port-forwarding for more controlled access.

**Actions**:
```bash
# 7.1 Port-forward frontend
kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app &
# Access: http://localhost:3000

# 7.2 Port-forward backend (for API testing)
kubectl port-forward svc/todo-backend 8000:8000 -n todo-app &
# Access: http://localhost:8000/docs (Swagger UI)
# Access: http://localhost:8000/health (Health check)

# 7.3 List all port-forwards
jobs
# To stop: kill %1, kill %2
```

---

## Step 8: Ingress Configuration (Optional)

**Description**: Configure Ingress for domain-based access.

**Actions**:
```bash
# 8.1 Get Minikube IP
MINIKUBE_IP=$(minikube ip)
echo $MINIKUBE_IP

# 8.2 Add to /etc/hosts (requires sudo)
echo "$MINIKUBE_IP todo.local" | sudo tee -a /etc/hosts

# 8.3 Verify Ingress resource
kubectl get ingress -n todo-app

# 8.4 Access via browser
# http://todo.local
```

---

# Phase 4: Health Verification

## Step 9: Verify Health Probes

**Description**: Confirm readiness and liveness probes are passing.

**Actions**:
```bash
# 9.1 Check backend pod probes
kubectl describe pod -l app=todo-backend -n todo-app | grep -A 10 "Readiness:"
kubectl describe pod -l app=todo-backend -n todo-app | grep -A 10 "Liveness:"

# 9.2 Expected output:
# Readiness: http-get http://:8000/health delay=5s timeout=3s period=10s #success=1 #failure=3
# Liveness:  http-get http://:8000/health delay=30s timeout=5s period=30s #success=1 #failure=5

# 9.3 Check frontend pod probes
kubectl describe pod -l app=todo-frontend -n todo-app | grep -A 10 "Readiness:"

# 9.4 Verify probe events (should show successful probes)
kubectl get events -n todo-app --field-selector reason=Unhealthy
# Expected: No events (healthy probes)
```

---

## Step 10: Test Health Endpoints

**Description**: Directly test health endpoints from within the cluster.

**Actions**:
```bash
# 10.1 Get backend pod name
BACKEND_POD=$(kubectl get pod -l app=todo-backend -n todo-app -o jsonpath='{.items[0].metadata.name}')

# 10.2 Curl health endpoint from within pod
kubectl exec -it $BACKEND_POD -n todo-app -- curl -s http://localhost:8000/health
# Expected: {"status": "healthy"} or similar

# 10.3 Verify environment variables are injected
kubectl exec -it $BACKEND_POD -n todo-app -- env | grep -E "(GEMINI|DATABASE|BETTER)"
# Expected: All three variables present (values hidden for security)

# 10.4 Test frontend health
FRONTEND_POD=$(kubectl get pod -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $FRONTEND_POD -n todo-app -- wget -qO- http://localhost:3000 | head -5
```

---

## Step 11: Verify Resource Usage

**Description**: Check resource consumption against limits.

**Actions**:
```bash
# 11.1 Check current resource usage
kubectl top pods -n todo-app
# Expected:
# NAME                          CPU(cores)   MEMORY(bytes)
# todo-backend-xxx              50m          150Mi
# todo-frontend-xxx             20m          80Mi

# 11.2 Verify within limits
kubectl describe pod -l app=todo-backend -n todo-app | grep -A 5 "Limits:"
# Expected: memory: 512Mi, cpu: 500m

# 11.3 Check for OOMKilled or resource issues
kubectl get events -n todo-app --field-selector reason=OOMKilled
# Expected: No events
```

---

# Phase 5: Functional Verification

## Step 12: End-to-End Testing

**Description**: Verify the complete user flow works.

**Actions**:
```bash
# 12.1 Access frontend
minikube service todo-frontend -n todo-app
# Browser opens to chat UI

# 12.2 Test chat functionality
# - Type a message like "Hello, can you help me manage tasks?"
# - Verify AI response is received

# 12.3 Test task creation
# - Type "Create a task called 'Test Kubernetes deployment'"
# - Verify task is created and listed

# 12.4 Verify in logs
kubectl logs -l app=todo-backend -n todo-app --tail=50 | grep -i "task\|chat"
```

---

## Step 13: Scaling Verification

**Description**: Verify the deployment can scale.

**Actions**:
```bash
# 13.1 Scale backend to 2 replicas
kubectl scale deployment todo-backend --replicas=2 -n todo-app

# 13.2 Watch new pod come up
kubectl get pods -n todo-app -w

# 13.3 Verify both pods are ready
kubectl get deployment todo-backend -n todo-app
# Expected: READY 2/2

# 13.4 Scale back to 1
kubectl scale deployment todo-backend --replicas=1 -n todo-app
```

**AI-Assisted Scaling**:
```bash
kubectl-ai "scale todo-backend deployment to 2 replicas in todo-app namespace"
```

---

# Phase 6: Troubleshooting

## Step 14: Common Issues Diagnosis

**Description**: Diagnose and fix common deployment issues.

### Issue: Pods in CrashLoopBackOff

```bash
# Diagnosis
kubectl logs <pod-name> -n todo-app --previous
kubectl describe pod <pod-name> -n todo-app

# Common causes:
# - Missing environment variables → Check secret exists
# - Application error → Check logs for stack trace
# - Resource exhaustion → Check kubectl top, describe node

# AI-Assisted Diagnosis
kubectl-ai "why is the todo-backend pod crashing in todo-app namespace"
kagent diagnose pod/<pod-name> -n todo-app
```

### Issue: Pods in Pending State

```bash
# Diagnosis
kubectl describe pod <pod-name> -n todo-app | grep -A 10 Events

# Common causes:
# - Insufficient resources → Reduce requests or increase Minikube resources
# - ImagePullBackOff → Check image name, run eval $(minikube docker-env)
# - Unbound PVC → Should not occur (we use external DB)

# AI-Assisted
kubectl-ai "show pods stuck in pending in todo-app and explain why"
```

### Issue: Service Not Accessible

```bash
# Diagnosis
kubectl get svc -n todo-app
kubectl get endpoints -n todo-app
kubectl describe svc todo-frontend -n todo-app

# Common causes:
# - No endpoints → Pod selector mismatch
# - Wrong port → Check service targetPort vs container port
# - NodePort not reachable → Use minikube service or port-forward

# AI-Assisted
kubectl-ai "test if todo-frontend service has healthy endpoints"
```

### Issue: Secrets Not Found

```bash
# Diagnosis
kubectl get secret todo-secrets -n todo-app
kubectl describe pod <pod-name> -n todo-app | grep -i secret

# Common causes:
# - Secret not created → Create secret before Helm install
# - Wrong namespace → Secrets are namespace-scoped
# - Wrong key name → Check secretKeyRef matches secret key

# Fix
kubectl create secret generic todo-secrets --namespace todo-app ...
# Then restart pods
kubectl rollout restart deployment todo-backend -n todo-app
```

---

## Step 15: AI-Assisted Troubleshooting Commands

**Description**: Use AI tools for intelligent diagnosis.

**kubectl-ai Commands**:
```bash
# Diagnose issues
kubectl-ai "show me pods not running in todo-app namespace and why"
kubectl-ai "get error logs from todo-backend deployment"
kubectl-ai "check if todo-frontend can reach todo-backend service"
kubectl-ai "list pods with high memory usage in todo-app"

# Generate commands
kubectl-ai "how do I check if secrets are mounted in backend pod"
kubectl-ai "show me recent events with warnings in todo-app"
```

**kagent Commands**:
```bash
# Cluster analysis
kagent analyze --namespace todo-app

# Pod diagnosis
kagent diagnose deployment/todo-backend -n todo-app
kagent diagnose service/todo-frontend -n todo-app

# Optimization suggestions
kagent suggest --resource-optimization -n todo-app
kagent suggest --security -n todo-app
```

---

# Phase 7: Cleanup & Documentation

## Step 16: Uninstall Procedure

**Description**: Clean uninstallation when needed.

**Actions**:
```bash
# 16.1 Uninstall Helm release
helm uninstall todo-chatbot -n todo-app

# 16.2 Verify pods are terminated
kubectl get pods -n todo-app
# Expected: No resources found

# 16.3 Delete secrets (if recreating)
kubectl delete secret todo-secrets -n todo-app

# 16.4 Delete namespace (complete cleanup)
kubectl delete namespace todo-app

# 16.5 Verify cleanup
kubectl get all -n todo-app
# Expected: Error: namespace not found
```

---

## Verification Checklist

### Deployment Health

- [ ] Namespace `todo-app` created
- [ ] Secret `todo-secrets` created with 3 keys
- [ ] Helm release `todo-chatbot` deployed successfully
- [ ] Backend pod `1/1 Running` within 60 seconds
- [ ] Frontend pod `1/1 Running` within 60 seconds
- [ ] No pods in `CrashLoopBackOff`, `Pending`, or `Error` state

### Configuration Compliance

- [ ] All pods have resource requests and limits defined
- [ ] All deployments have readiness probes configured
- [ ] All deployments have liveness probes configured
- [ ] Secrets mounted via `secretKeyRef` (not plaintext)
- [ ] ConfigMap used for non-sensitive config

### Connectivity Verification

- [ ] Frontend accessible via `minikube service`
- [ ] Frontend accessible via `kubectl port-forward :3000`
- [ ] Backend API accessible via `kubectl port-forward :8000`
- [ ] Health endpoints return 200 OK
- [ ] Frontend can reach backend service

### Functional Verification

- [ ] Chat UI loads in browser
- [ ] User can send messages and receive AI responses
- [ ] Task creation via chat works
- [ ] Task listing via chat works
- [ ] No errors in pod logs

### AI Tools Documentation

- [ ] At least 3 kubectl-ai commands used
- [ ] kagent health analysis run
- [ ] Troubleshooting scenario documented
- [ ] Screenshots/logs saved for demonstration

---

## Complexity Tracking

No constitution violations requiring justification. Standard cloud-native deployment patterns applied.

| Principle | Status | Notes |
|-----------|--------|-------|
| Secrets Management | ✅ Compliant | K8s Secrets only, no plaintext |
| Resource Limits | ✅ Compliant | 256-512Mi backend, 128-256Mi frontend |
| Health Probes | ✅ Compliant | Readiness + Liveness on both |
| AI Tools | ✅ Compliant | kubectl-ai, kagent documented |

---

## Success Metrics

| Metric | Target | Verification |
|--------|--------|--------------|
| Deployment time | < 2 minutes | Timed `helm install` |
| Pod ready time | < 60 seconds | `kubectl get pods -w` |
| Probe success | 100% | No Unhealthy events |
| Service access | 2+ methods | minikube service + port-forward |
| Secrets secure | 0 plaintext | Audit manifests, logs |
| AI tools used | 3+ commands | Document in PHR |

---

## Next Steps

1. **Execute `/sp.tasks`** to generate detailed implementation tasks
2. **Create secrets** before Helm deployment
3. **Run Helm install** with verification
4. **Test all access methods** and capture screenshots
5. **Document AI tool usage** for hackathon demonstration
6. **Proceed to Chunk E** (AIOps Troubleshooting) for advanced diagnosis

---

## References

- **Spec**: [014-helm-deployment/spec.md](./spec.md)
- **Constitution**: [specs/phase4/constitution.md](../phase4/constitution.md)
- **Helm Docs**: https://helm.sh/docs/
- **kubectl Cheat Sheet**: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- **Chunk C**: [013-minikube-cluster-setup](../013-minikube-cluster-setup/) (prerequisite)
- **Chunk B**: [012-helm-chart-authoring](../012-helm-chart-authoring/) (Helm chart source)
