# Chunk E Implementation Plan: AIOps Troubleshooting & Optimization

**Branch**: `015-aiops-troubleshooting` | **Date**: 2026-01-31 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/015-aiops-troubleshooting/spec.md`
**Phase**: IV (Local Kubernetes Deployment)
**Skill Demonstrated**: 3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)

## Summary

Implement AI-assisted troubleshooting and optimization workflows for the deployed Todo AI Chatbot application. This plan covers installation and configuration of kubectl-ai and kagent, diagnostic workflows for common failure scenarios (CrashLoopBackOff, Pending, OOMKilled), health analysis and optimization suggestions, and comprehensive documentation for hackathon demonstration.

## Technical Context

**Language/Version**: Bash scripts, kubectl-ai CLI, kagent CLI
**Primary Dependencies**: kubectl 1.28+, kubectl-ai (latest), kagent (latest), Minikube cluster (from Chunk C)
**Storage**: N/A (diagnostic tooling, no persistence)
**Testing**: Intentional failure scenarios, diagnostic command verification
**Target Platform**: WSL2/Linux/macOS with deployed Minikube cluster
**Project Type**: DevOps/Operations (AIOps)
**Performance Goals**: Diagnosis under 60 seconds, command generation under 5 seconds
**Constraints**: Network access for AI inference (kubectl-ai/kagent may use cloud APIs)
**Scale/Scope**: Single namespace (todo-app), 2 deployments, diagnostics and optimization

## Constitution Check (Phase IV)

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Requirement | Compliance | Evidence |
|-----------|-------------|------------|----------|
| **I. Spec-Driven Development** | All artifacts from specs | ✅ PASS | Following 015-aiops-troubleshooting spec |
| **II. AI-Assisted DevOps First** | Prefer AI tools | ✅ PASS | kubectl-ai + kagent as primary tools |
| **III. Stateless Container Design** | No data in pods | ✅ PASS | Diagnostic only; no state changes |
| **IV. Security Through K8s Secrets** | Secrets via K8s | ✅ PASS | Secrets already configured (Chunk D) |
| **V. Resource-Efficient Local** | Respect Minikube limits | ✅ PASS | Optimization suggestions reduce usage |
| **VI. Production-Ready Config** | Probes, limits | ✅ PASS | Verifies probes/limits via analysis |
| **VII. Iterative Refinement via AI** | AI-assisted troubleshooting | ✅ PASS | Core focus of this chunk |

**Gate Status**: ✅ PASSED - All 7 principles satisfied.

## Project Structure

### Documentation (this feature)

```text
specs/015-aiops-troubleshooting/
├── spec.md              # Feature specification (exists)
├── plan.md              # This file
├── research.md          # Phase 0: AI tool research
├── error-reference.md   # Common errors & fixes guide
└── tasks.md             # Phase 2 output (/sp.tasks command)
```

### Source Code (repository root)

```text
# Documentation artifacts
docs/
├── TROUBLESHOOTING.md        # AI-assisted troubleshooting guide
├── AIOPS-DEMO.md             # Hackathon demonstration script
└── screenshots/              # Evidence for hackathon
    ├── kubectl-ai-*.png
    └── kagent-*.png

scripts/
└── aiops/
    ├── install-ai-tools.sh   # Tool installation script
    ├── diagnose.sh           # Automated diagnosis script
    └── health-check.sh       # Health analysis wrapper
```

**Structure Decision**: DevOps/Documentation project - diagnostic scripts and guides, no application code changes.

---

# Phase 0: AI Tool Installation & Configuration

## Step 1: Install kubectl-ai

**Description**: Install kubectl-ai for natural language Kubernetes command generation.

**Installation Options**:

### Option A: Homebrew (macOS/Linux)
```bash
# 1.1 Install via Homebrew
brew install kubectl-ai

# 1.2 Verify installation
kubectl-ai --version
# Expected: kubectl-ai version x.x.x
```

### Option B: Go Install
```bash
# 1.1 Install via Go
go install github.com/sozercan/kubectl-ai@latest

# 1.2 Ensure Go bin is in PATH
export PATH=$PATH:$(go env GOPATH)/bin

# 1.3 Verify installation
kubectl-ai --version
```

### Option C: Binary Download
```bash
# 1.1 Download latest release
curl -LO https://github.com/sozercan/kubectl-ai/releases/latest/download/kubectl-ai_linux_amd64.tar.gz

# 1.2 Extract and install
tar -xzf kubectl-ai_linux_amd64.tar.gz
sudo mv kubectl-ai /usr/local/bin/

# 1.3 Verify installation
kubectl-ai --version
```

**Configuration**:
```bash
# 1.4 Set API key (OpenAI or Azure OpenAI)
export OPENAI_API_KEY="your-openai-api-key"
# OR for Azure
export AZURE_OPENAI_ENDPOINT="https://your-endpoint.openai.azure.com"
export AZURE_OPENAI_API_KEY="your-azure-key"

# 1.5 Add to shell profile for persistence
echo 'export OPENAI_API_KEY="your-key"' >> ~/.bashrc

# 1.6 Test kubectl-ai
kubectl-ai "list all pods"
# Expected: Generates and optionally executes kubectl get pods
```

---

## Step 2: Install kagent (or Alternative)

**Description**: Install kagent for cluster health analysis and optimization.

**Note**: kagent may be a conceptual tool. If unavailable, use alternatives:
- **k9s**: Terminal-based Kubernetes UI with diagnostics
- **kubectl-doctor**: Cluster health diagnostics
- **Lens**: Desktop Kubernetes IDE with analysis

### Option A: k9s (Recommended Alternative)
```bash
# 2.1 Install k9s
brew install k9s
# OR
curl -sS https://webinstall.dev/k9s | bash

# 2.2 Verify installation
k9s version

# 2.3 Launch k9s for interactive diagnostics
k9s -n todo-app
```

### Option B: kubectl-doctor
```bash
# 2.1 Install kubectl-doctor
kubectl krew install doctor

# 2.2 Run health check
kubectl doctor -n todo-app
```

### Option C: Custom Analysis Script (Fallback)
```bash
#!/bin/bash
# kagent-simulate.sh - Simulates kagent functionality

echo "=== Namespace Health Analysis: $1 ==="
echo ""
echo "## Pod Status"
kubectl get pods -n $1 -o wide
echo ""
echo "## Resource Usage"
kubectl top pods -n $1 2>/dev/null || echo "Metrics not available"
echo ""
echo "## Recent Events"
kubectl get events -n $1 --sort-by='.lastTimestamp' | tail -10
echo ""
echo "## Warnings"
kubectl get events -n $1 --field-selector type=Warning
echo ""
echo "## Configuration Issues"
kubectl get pods -n $1 -o json | jq -r '
  .items[] |
  select(.spec.containers[].resources.limits == null) |
  "WARNING: Pod \(.metadata.name) missing resource limits"
'
```

---

## Step 3: Verify Tool Connectivity

**Description**: Confirm AI tools can communicate with APIs and cluster.

**Actions**:
```bash
# 3.1 Verify kubectl context
kubectl config current-context
# Expected: minikube

# 3.2 Verify cluster access
kubectl cluster-info
# Expected: Kubernetes control plane running at...

# 3.3 Test kubectl-ai basic query
kubectl-ai "how many nodes are in the cluster"
# Expected: Generates kubectl get nodes command

# 3.4 Test namespace access
kubectl-ai "list pods in todo-app namespace"
# Expected: Generates kubectl get pods -n todo-app
```

---

# Phase 1: Common Failure Scenarios & Diagnosis

## Step 4: CrashLoopBackOff Diagnosis

**Description**: Diagnose and resolve CrashLoopBackOff failures using AI tools.

### Scenario Setup (Intentional Failure)
```bash
# 4.1 Create a failing pod for testing
kubectl run crash-test --image=busybox -n todo-app -- /bin/sh -c "exit 1"

# 4.2 Wait for CrashLoopBackOff
kubectl get pods -n todo-app -w
# Watch for crash-test pod to enter CrashLoopBackOff
```

### AI-Assisted Diagnosis
```bash
# 4.3 Use kubectl-ai for diagnosis
kubectl-ai "why is the crash-test pod crashing in todo-app namespace"
# Expected: Suggests checking logs with kubectl logs

kubectl-ai "get the last error from crash-test pod"
# Expected: kubectl logs crash-test -n todo-app --previous

# 4.4 Standard kubectl fallback
kubectl logs crash-test -n todo-app --previous
kubectl describe pod crash-test -n todo-app | grep -A 20 "Events:"
```

### Resolution Pattern
```bash
# 4.5 Document the pattern
# CrashLoopBackOff Resolution:
# 1. Check pod logs: kubectl logs <pod> --previous
# 2. Check events: kubectl describe pod <pod>
# 3. Verify env vars: kubectl exec <pod> -- env
# 4. Check resource limits: kubectl describe pod <pod> | grep -A 5 Limits

# 4.6 Cleanup test pod
kubectl delete pod crash-test -n todo-app
```

---

## Step 5: Pending Pod Diagnosis

**Description**: Diagnose pods stuck in Pending state.

### Scenario Setup (Intentional Failure)
```bash
# 5.1 Create a pod with impossible resource request
cat <<EOF | kubectl apply -n todo-app -f -
apiVersion: v1
kind: Pod
metadata:
  name: pending-test
spec:
  containers:
  - name: nginx
    image: nginx
    resources:
      requests:
        memory: "100Gi"
        cpu: "100"
EOF

# 5.2 Observe Pending state
kubectl get pods -n todo-app pending-test
# Expected: STATUS Pending
```

### AI-Assisted Diagnosis
```bash
# 5.3 Use kubectl-ai for diagnosis
kubectl-ai "why is pending-test pod not starting in todo-app"
# Expected: Suggests checking events for scheduling issues

kubectl-ai "show me scheduling issues in todo-app namespace"
# Expected: kubectl get events --field-selector reason=FailedScheduling

# 5.4 Standard kubectl fallback
kubectl describe pod pending-test -n todo-app | grep -A 10 "Events:"
# Expected: Shows FailedScheduling with resource constraint message
```

### Resolution Pattern
```bash
# 5.5 Document the pattern
# Pending Pod Resolution:
# 1. Check events: kubectl describe pod <pod> (look for FailedScheduling)
# 2. Check node resources: kubectl describe nodes | grep -A 10 Allocatable
# 3. Reduce resource requests or increase cluster capacity
# 4. Check node selectors/taints/tolerations

# 5.6 Cleanup test pod
kubectl delete pod pending-test -n todo-app
```

---

## Step 6: OOMKilled Diagnosis

**Description**: Diagnose containers killed due to memory limits.

### Scenario Setup (Intentional Failure)
```bash
# 6.1 Create a pod that will OOMKill
cat <<EOF | kubectl apply -n todo-app -f -
apiVersion: v1
kind: Pod
metadata:
  name: oom-test
spec:
  containers:
  - name: stress
    image: polinux/stress
    command: ["stress"]
    args: ["--vm", "1", "--vm-bytes", "500M"]
    resources:
      limits:
        memory: "100Mi"
EOF

# 6.2 Wait for OOMKilled
kubectl get pods -n todo-app oom-test -w
# Watch for OOMKilled status
```

### AI-Assisted Diagnosis
```bash
# 6.3 Use kubectl-ai for diagnosis
kubectl-ai "why was oom-test killed in todo-app"
# Expected: Identifies OOMKilled reason

kubectl-ai "how much memory was oom-test using before crash"
# Expected: Suggests kubectl top or describe

# 6.4 Standard kubectl fallback
kubectl describe pod oom-test -n todo-app | grep -A 5 "Last State:"
# Expected: Shows Reason: OOMKilled
```

### Resolution Pattern
```bash
# 6.5 Document the pattern
# OOMKilled Resolution:
# 1. Check last state: kubectl describe pod <pod> (look for OOMKilled)
# 2. Check resource usage: kubectl top pod <pod>
# 3. Increase memory limits or optimize application
# 4. Profile application for memory leaks

# 6.6 Cleanup test pod
kubectl delete pod oom-test -n todo-app
```

---

## Step 7: ImagePullBackOff Diagnosis

**Description**: Diagnose image pull failures.

### Scenario Setup (Intentional Failure)
```bash
# 7.1 Create a pod with non-existent image
kubectl run imagepull-test --image=nonexistent-image:v999 -n todo-app

# 7.2 Wait for ImagePullBackOff
kubectl get pods -n todo-app imagepull-test -w
```

### AI-Assisted Diagnosis
```bash
# 7.3 Use kubectl-ai for diagnosis
kubectl-ai "why can't imagepull-test pull its image in todo-app"
# Expected: Identifies image pull failure

kubectl-ai "check image pull status for pods in todo-app"
# Expected: kubectl describe pod with events

# 7.4 Standard kubectl fallback
kubectl describe pod imagepull-test -n todo-app | grep -A 10 "Events:"
# Expected: Shows Failed to pull image, ImagePullBackOff
```

### Resolution Pattern
```bash
# 7.5 Document the pattern
# ImagePullBackOff Resolution:
# 1. Check events: kubectl describe pod <pod>
# 2. Verify image name and tag
# 3. Check registry access (imagePullSecrets)
# 4. For local images: eval $(minikube docker-env) && docker build

# 7.6 Cleanup test pod
kubectl delete pod imagepull-test -n todo-app
```

---

# Phase 2: Health Analysis & Optimization

## Step 8: Namespace Health Analysis

**Description**: Run comprehensive health check on the todo-app namespace.

**Actions**:
```bash
# 8.1 Full health analysis using kubectl-ai
kubectl-ai "give me a complete health report for todo-app namespace"

# 8.2 Check pod health
kubectl-ai "are all pods healthy in todo-app"

# 8.3 Check resource usage
kubectl-ai "show resource utilization for todo-app namespace"
kubectl top pods -n todo-app

# 8.4 Check for warnings
kubectl-ai "show any warnings or errors in todo-app"
kubectl get events -n todo-app --field-selector type=Warning

# 8.5 Using k9s alternative
k9s -n todo-app
# Navigate to pods view, check status indicators
```

### Health Report Template
```bash
#!/bin/bash
# health-report.sh - Generate comprehensive health report

NAMESPACE=${1:-todo-app}

echo "====================================="
echo "  NAMESPACE HEALTH REPORT: $NAMESPACE"
echo "  Generated: $(date)"
echo "====================================="

echo -e "\n## 1. POD STATUS"
kubectl get pods -n $NAMESPACE -o wide

echo -e "\n## 2. DEPLOYMENT STATUS"
kubectl get deployments -n $NAMESPACE

echo -e "\n## 3. SERVICE STATUS"
kubectl get svc -n $NAMESPACE

echo -e "\n## 4. RESOURCE USAGE"
kubectl top pods -n $NAMESPACE 2>/dev/null || echo "Metrics not available"

echo -e "\n## 5. RECENT EVENTS"
kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp' | tail -15

echo -e "\n## 6. WARNINGS"
kubectl get events -n $NAMESPACE --field-selector type=Warning

echo -e "\n## 7. PROBE STATUS"
for pod in $(kubectl get pods -n $NAMESPACE -o jsonpath='{.items[*].metadata.name}'); do
  echo "--- $pod ---"
  kubectl describe pod $pod -n $NAMESPACE | grep -A 3 -E "Readiness:|Liveness:"
done

echo -e "\n## 8. RESOURCE LIMITS CHECK"
kubectl get pods -n $NAMESPACE -o json | jq -r '
  .items[] |
  select(.spec.containers[].resources.limits == null) |
  "⚠️  WARNING: \(.metadata.name) missing resource limits"
'

echo -e "\n====================================="
echo "  HEALTH REPORT COMPLETE"
echo "====================================="
```

---

## Step 9: Optimization Suggestions

**Description**: Get AI-driven optimization recommendations.

**Actions**:
```bash
# 9.1 Resource right-sizing
kubectl-ai "suggest optimal resource limits for pods in todo-app based on current usage"

# 9.2 Check for oversized requests
kubectl-ai "find pods with resource requests much higher than actual usage in todo-app"

# 9.3 Configuration best practices
kubectl-ai "what best practice improvements can I make to todo-app deployments"

# 9.4 Manual resource analysis
kubectl top pods -n todo-app
kubectl get pods -n todo-app -o json | jq -r '
  .items[] |
  "\(.metadata.name): requests=\(.spec.containers[0].resources.requests // "none"), limits=\(.spec.containers[0].resources.limits // "none")"
'

# 9.5 Compare usage vs limits
# Backend: Check if 512Mi limit is appropriate
# Frontend: Check if 256Mi limit is appropriate
```

### Optimization Recommendations Template
```markdown
## Resource Optimization Report

### Backend (todo-backend)
- **Current Limits**: 512Mi memory, 500m CPU
- **Observed Usage**: XXX Mi memory, XXX m CPU
- **Recommendation**: [Keep/Reduce/Increase] based on observed p95

### Frontend (todo-frontend)
- **Current Limits**: 256Mi memory, 250m CPU
- **Observed Usage**: XXX Mi memory, XXX m CPU
- **Recommendation**: [Keep/Reduce/Increase] based on observed p95

### Best Practices Compliance
- [x] Resource requests defined
- [x] Resource limits defined
- [x] Readiness probes configured
- [x] Liveness probes configured
- [x] Secrets via Kubernetes Secrets
- [ ] HPA configured (future enhancement)
- [ ] PodDisruptionBudget (future enhancement)
```

---

# Phase 3: Natural Language Command Generation

## Step 10: Common Operations via kubectl-ai

**Description**: Document natural language queries for common operations.

### Pod Operations
```bash
# 10.1 View pods
kubectl-ai "list all pods in todo-app with their IPs"
kubectl-ai "show pods that are not running in todo-app"
kubectl-ai "find pods that have restarted more than twice"

# 10.2 View logs
kubectl-ai "show last 50 lines of todo-backend logs"
kubectl-ai "get error logs from todo-backend in last 10 minutes"
kubectl-ai "follow logs from todo-frontend"

# 10.3 Resource usage
kubectl-ai "how much memory is todo-backend using"
kubectl-ai "list pods by CPU usage in todo-app"
kubectl-ai "is there memory pressure on any nodes"
```

### Deployment Operations
```bash
# 10.4 Scaling
kubectl-ai "scale todo-backend to 2 replicas"
kubectl-ai "set todo-frontend deployment to 0 replicas"

# 10.5 Updates
kubectl-ai "restart todo-backend deployment"
kubectl-ai "rollback todo-backend to previous version"

# 10.6 Status
kubectl-ai "show deployment status in todo-app"
kubectl-ai "when was todo-backend last updated"
```

### Networking Operations
```bash
# 10.7 Service checks
kubectl-ai "show services in todo-app with their endpoints"
kubectl-ai "can todo-frontend reach todo-backend service"
kubectl-ai "test DNS for todo-backend.todo-app.svc.cluster.local"

# 10.8 Connectivity tests
kubectl-ai "exec into todo-backend and curl todo-frontend:3000"
kubectl-ai "check if port 8000 is open on todo-backend"
```

### Configuration Queries
```bash
# 10.9 Secrets and ConfigMaps
kubectl-ai "list secrets in todo-app"
kubectl-ai "check if todo-backend has GEMINI_API_KEY set"
kubectl-ai "show environment variables in todo-backend pod"

# 10.10 Resource configuration
kubectl-ai "find pods without memory limits in todo-app"
kubectl-ai "which deployments are missing readiness probes"
```

---

# Phase 4: Final Verification Checklist

## Step 11: Comprehensive Verification

**Description**: Execute complete verification checklist for deployment readiness.

### Deployment Health Verification
```bash
# 11.1 All pods running
kubectl get pods -n todo-app
# Expected: All pods 1/1 Running

# 11.2 No error states
kubectl get pods -n todo-app | grep -E "CrashLoopBackOff|Pending|Error|ImagePullBackOff"
# Expected: No output (no errors)

# 11.3 No recent restarts
kubectl get pods -n todo-app -o jsonpath='{range .items[*]}{.metadata.name}: {.status.containerStatuses[0].restartCount}{"\n"}{end}'
# Expected: 0 restarts for all pods

# 11.4 Deployments ready
kubectl get deployments -n todo-app
# Expected: READY matches DESIRED for all
```

### Configuration Compliance Verification
```bash
# 11.5 Resource limits defined
kubectl get pods -n todo-app -o json | jq '.items[].spec.containers[].resources'
# Expected: requests and limits for all containers

# 11.6 Probes configured
kubectl describe deployments -n todo-app | grep -E "Readiness:|Liveness:"
# Expected: Both probes on all deployments

# 11.7 Secrets properly mounted
kubectl exec -it $(kubectl get pod -l app=todo-backend -n todo-app -o jsonpath='{.items[0].metadata.name}') -n todo-app -- env | grep -E "GEMINI|DATABASE|BETTER"
# Expected: All three variables present
```

### Connectivity Verification
```bash
# 11.8 Frontend accessible
minikube service todo-frontend -n todo-app --url
# Access URL in browser

# 11.9 Backend health
kubectl exec -it $(kubectl get pod -l app=todo-backend -n todo-app -o jsonpath='{.items[0].metadata.name}') -n todo-app -- curl -s http://localhost:8000/health
# Expected: {"status": "healthy"}

# 11.10 Service discovery
kubectl exec -it $(kubectl get pod -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].metadata.name}') -n todo-app -- nslookup todo-backend.todo-app.svc.cluster.local
# Expected: Resolves to service IP
```

### Functional Verification
```bash
# 11.11 Open frontend in browser
minikube service todo-frontend -n todo-app

# 11.12 Test chat functionality
# - Send message: "Hello"
# - Verify AI response

# 11.13 Test task creation
# - Send: "Create a task called Test Kubernetes"
# - Verify task created

# 11.14 Test task listing
# - Send: "List my tasks"
# - Verify tasks displayed
```

---

## Step 12: AI Tools Documentation for Hackathon

**Description**: Document all AI tool usage for demonstration.

### Required Documentation
```markdown
## AI Tools Usage Log

### kubectl-ai Commands Used
| # | Natural Language Query | Generated Command | Result |
|---|------------------------|-------------------|--------|
| 1 | "list pods in todo-app" | kubectl get pods -n todo-app | ✅ |
| 2 | "why is pod crashing" | kubectl logs <pod> --previous | ✅ |
| 3 | "show memory usage" | kubectl top pods -n todo-app | ✅ |
| 4 | "scale backend to 2" | kubectl scale deployment... | ✅ |
| 5 | "check pod health" | kubectl describe pod... | ✅ |

### kagent/k9s Analysis Results
| Analysis Type | Finding | Action Taken |
|--------------|---------|--------------|
| Health Check | All pods healthy | None needed |
| Resource Usage | Backend at 40% limit | Optimal |
| Configuration | All probes configured | None needed |
| Warnings | None | - |

### Screenshots/Logs
- [ ] Screenshot: kubectl-ai diagnosis of CrashLoopBackOff
- [ ] Screenshot: k9s pod status view
- [ ] Log: Health report output
- [ ] Screenshot: Successful chat interaction
```

---

# Phase 5: Error Reference Documentation

## Step 13: Create Error Reference Guide

**Description**: Create comprehensive error reference for offline troubleshooting.

### Error Reference (error-reference.md)
```markdown
# Kubernetes Error Reference Guide

## Quick Diagnosis Commands

| Error State | Quick Check Command |
|-------------|-------------------|
| CrashLoopBackOff | `kubectl logs <pod> --previous -n todo-app` |
| Pending | `kubectl describe pod <pod> -n todo-app \| grep -A 10 Events` |
| OOMKilled | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Last State"` |
| ImagePullBackOff | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Failed"` |

## Error Details

### 1. CrashLoopBackOff
**Symptoms**: Pod repeatedly crashes and restarts, STATUS shows CrashLoopBackOff
**Common Causes**:
- Application error (check logs)
- Missing environment variables
- Incorrect command/entrypoint
- Insufficient resources

**Diagnosis**:
```bash
kubectl logs <pod> -n todo-app --previous
kubectl describe pod <pod> -n todo-app
```

**Fixes**:
1. Check logs for error message
2. Verify all required env vars are set
3. Check resource limits are adequate
4. Test container locally

### 2. Pending
**Symptoms**: Pod won't schedule, STATUS shows Pending
**Common Causes**:
- Insufficient cluster resources
- Node selector mismatch
- Unbound PersistentVolumeClaim
- Node taints without tolerations

**Diagnosis**:
```bash
kubectl describe pod <pod> -n todo-app | grep -A 20 Events
kubectl describe nodes | grep -A 5 Allocatable
```

**Fixes**:
1. Reduce resource requests
2. Add more capacity (increase Minikube resources)
3. Check node selectors match available nodes
4. Verify PVCs are bound

### 3. OOMKilled
**Symptoms**: Container terminates, Last State shows OOMKilled
**Common Causes**:
- Memory limit too low
- Memory leak in application
- Unexpected memory spike

**Diagnosis**:
```bash
kubectl describe pod <pod> -n todo-app | grep -A 10 "Last State"
kubectl top pod <pod> -n todo-app
```

**Fixes**:
1. Increase memory limit
2. Profile application for leaks
3. Add memory request equal to expected usage

### 4. ImagePullBackOff
**Symptoms**: Pod can't start, STATUS shows ImagePullBackOff
**Common Causes**:
- Incorrect image name or tag
- Private registry without credentials
- Network issues reaching registry

**Diagnosis**:
```bash
kubectl describe pod <pod> -n todo-app | grep -A 10 "Failed"
```

**Fixes**:
1. Verify image name and tag exist
2. For Minikube local: `eval $(minikube docker-env) && docker build`
3. Add imagePullSecrets for private registries
4. Check network connectivity

### 5. CreateContainerConfigError
**Symptoms**: Pod stuck, STATUS shows CreateContainerConfigError
**Common Causes**:
- Missing Secret or ConfigMap
- Incorrect key reference

**Diagnosis**:
```bash
kubectl describe pod <pod> -n todo-app | grep -A 5 "Error"
kubectl get secret -n todo-app
kubectl get configmap -n todo-app
```

**Fixes**:
1. Create missing Secret/ConfigMap
2. Verify key names match references
3. Check namespace matches
```

---

## Verification Checklist

### Deployment Health
- [ ] All pods `Running` with `1/1` ready
- [ ] No `CrashLoopBackOff`, `Pending`, or `Error` states
- [ ] All deployments at desired replica count
- [ ] No recent pod restarts (< 10 minutes)

### Configuration Compliance
- [ ] Resource requests and limits defined
- [ ] Readiness probes configured
- [ ] Liveness probes configured
- [ ] Secrets properly mounted

### Connectivity
- [ ] Frontend accessible via browser
- [ ] Backend health endpoint returns 200
- [ ] Service discovery works (DNS resolution)
- [ ] External services reachable (Neon, Gemini)

### AI Tools Documentation
- [ ] 5+ kubectl-ai commands used and logged
- [ ] Health analysis completed (kagent/k9s)
- [ ] 1+ troubleshooting scenario demonstrated
- [ ] Screenshots/logs captured for hackathon

### Functional
- [ ] Chat UI loads
- [ ] AI responses received
- [ ] Task CRUD operations work
- [ ] End-to-end flow verified

---

## Complexity Tracking

No constitution violations. Standard AIOps diagnostic patterns applied.

---

## Success Metrics

| Metric | Target | Verification |
|--------|--------|--------------|
| Diagnosis time | < 60 seconds | Timed troubleshooting scenario |
| Command accuracy | > 90% | kubectl-ai command validation |
| Health analysis coverage | 100% | All components checked |
| Error reference | 10+ errors | error-reference.md |
| AI commands documented | 5+ | Usage log in documentation |
| Screenshots/logs | 4+ | Evidence for hackathon |

---

## Next Steps

1. **Execute `/sp.tasks`** to generate detailed implementation tasks
2. **Install AI tools** (kubectl-ai, k9s)
3. **Run failure scenarios** and document diagnosis
4. **Complete health analysis** and optimization review
5. **Document all AI tool usage** for hackathon demonstration
6. **Create final verification report**

---

## References

- **Spec**: [015-aiops-troubleshooting/spec.md](./spec.md)
- **Constitution**: [specs/phase4/constitution.md](../phase4/constitution.md)
- **kubectl-ai**: https://github.com/sozercan/kubectl-ai
- **k9s**: https://k9scli.io/
- **Chunk C**: [013-minikube-cluster-setup](../013-minikube-cluster-setup/) (cluster prerequisite)
- **Chunk D**: [014-helm-deployment](../014-helm-deployment/) (deployment prerequisite)
