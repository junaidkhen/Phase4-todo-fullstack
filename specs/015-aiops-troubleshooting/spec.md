# Feature Specification: AIOps Troubleshooting & Optimization

**Feature Branch**: `015-aiops-troubleshooting`
**Created**: 2026-01-31
**Status**: Complete
**Completed**: 2026-02-05
**Input**: User description: "Chunk E: AIOps Troubleshooting & Optimization - Use AI tools for debugging and improving deployment"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Diagnose Pod Failures with AI Assistance (Priority: P1)

As a developer, when my pods fail to start or crash unexpectedly, I want to use AI-assisted diagnostic tools to quickly understand the root cause so that I can resolve issues faster than manually parsing logs and events.

**Why this priority**: Pod failures are the most common and impactful deployment issues. Fast diagnosis directly reduces downtime and developer frustration.

**Independent Test**: Can be fully tested by intentionally creating a failing pod (bad image, missing secret) and using kubectl-ai to diagnose the issue.

**Acceptance Scenarios**:

1. **Given** a pod is in `CrashLoopBackOff` state, **When** I run a natural language diagnostic query, **Then** I receive an explanation of the failure reason and suggested fix within 30 seconds.

2. **Given** a pod is stuck in `Pending` state, **When** I ask the AI tool to diagnose, **Then** I receive information about resource constraints or scheduling issues preventing pod placement.

3. **Given** multiple pods have different failure modes, **When** I query for namespace health, **Then** I receive a prioritized list of issues with the most critical first.

---

### User Story 2 - Generate Kubectl Commands from Natural Language (Priority: P1)

As a developer who is learning Kubernetes, I want to describe what I need in plain English and receive the correct kubectl command so that I can accomplish tasks without memorizing complex syntax.

**Why this priority**: Reduces the learning curve for Kubernetes operations and prevents command syntax errors that waste time.

**Independent Test**: Can be tested by describing common operations in natural language and verifying the generated commands work correctly.

**Acceptance Scenarios**:

1. **Given** I need to view pod logs, **When** I type "show me the last 50 lines of backend logs", **Then** I receive the correct `kubectl logs` command with appropriate flags.

2. **Given** I need to check resource usage, **When** I ask "how much memory is the backend using", **Then** I receive `kubectl top` or equivalent command with namespace context.

3. **Given** I need to debug networking, **When** I describe "test if frontend can reach backend", **Then** I receive commands for exec, curl, or network debugging.

---

### User Story 3 - Analyze Cluster Health (Priority: P2)

As a developer, I want to run automated health analysis on my namespace to proactively identify issues before they cause failures so that I can maintain a healthy deployment.

**Why this priority**: Proactive health monitoring prevents issues rather than just reacting to failures. Important for production-readiness but less urgent than active troubleshooting.

**Independent Test**: Can be tested by running health analysis on a deployed namespace and verifying it identifies known issues (if any) or confirms healthy state.

**Acceptance Scenarios**:

1. **Given** a deployed application with all pods running, **When** I run health analysis, **Then** I receive a summary showing all components healthy with resource utilization metrics.

2. **Given** a deployment with suboptimal configuration (no resource limits), **When** I run health analysis, **Then** I receive warnings about missing best practices with remediation suggestions.

3. **Given** a deployment consuming excessive resources, **When** I run analysis, **Then** I receive optimization recommendations with estimated resource savings.

---

### User Story 4 - Receive Optimization Suggestions (Priority: P2)

As a developer, I want AI tools to suggest optimizations for my Kubernetes deployment so that I can improve resource efficiency and follow cloud-native best practices.

**Why this priority**: Optimization improves resource usage and cost efficiency. Important for production but secondary to basic troubleshooting capabilities.

**Independent Test**: Can be tested by deploying with intentionally suboptimal settings and verifying optimization suggestions are provided.

**Acceptance Scenarios**:

1. **Given** pods running without resource limits, **When** I request optimization suggestions, **Then** I receive recommended memory and CPU limits based on observed usage.

2. **Given** pods with oversized resource requests, **When** I analyze for optimization, **Then** I receive suggestions to right-size resources based on actual consumption.

3. **Given** a healthy deployment, **When** I request optimization review, **Then** I receive confirmation of good practices and any minor improvement opportunities.

---

### User Story 5 - Reference Common Error Fixes (Priority: P3)

As a developer, I want access to a curated reference of common Kubernetes errors and their fixes so that I can resolve known issues without needing AI tools for every problem.

**Why this priority**: Provides offline capability and builds team knowledge. Lower priority because AI tools can provide this information dynamically.

**Independent Test**: Can be tested by looking up specific error codes/messages and verifying the fixes are accurate and actionable.

**Acceptance Scenarios**:

1. **Given** I encounter `ImagePullBackOff`, **When** I check the reference, **Then** I find the common causes (wrong image name, missing registry auth, network issues) and step-by-step fixes.

2. **Given** I encounter `CrashLoopBackOff`, **When** I check the reference, **Then** I find diagnostic steps (check logs, verify env vars, check resource limits) and common solutions.

3. **Given** I encounter `OOMKilled`, **When** I check the reference, **Then** I find explanation of memory limits and steps to increase or optimize memory usage.

---

### Edge Cases

- What happens when AI tools are not installed or unavailable? Fallback to standard kubectl commands should be documented.
- What happens when the cluster is completely unreachable? Tools should fail gracefully with clear network/connectivity error messages.
- What happens when namespace doesn't exist? Clear error message indicating namespace not found.
- What happens when diagnosis is inconclusive? AI should acknowledge uncertainty and suggest additional data gathering steps.
- What happens when multiple issues exist simultaneously? Prioritize by severity (CrashLoopBackOff > Pending > Warning events).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Operator MUST be able to diagnose pod failures using natural language queries
- **FR-002**: System MUST translate natural language descriptions into valid kubectl commands
- **FR-003**: System MUST provide explanations of error states in plain English
- **FR-004**: Operator MUST be able to run automated health analysis on a namespace
- **FR-005**: System MUST identify configuration issues that violate best practices
- **FR-006**: System MUST provide optimization suggestions for resource usage
- **FR-007**: System MUST prioritize multiple issues by severity when presenting results
- **FR-008**: Operator MUST have access to a reference guide of common errors and fixes
- **FR-009**: System MUST gracefully handle cases where AI tools are unavailable (fallback to standard commands)
- **FR-010**: System MUST provide clear next steps when diagnosis is inconclusive
- **FR-011**: Operator MUST be able to verify deployment readiness with a final checklist
- **FR-012**: System MUST document AI tool usage for hackathon demonstration purposes

### Key Entities

- **Diagnostic Query**: A natural language question about cluster or pod state; triggers AI analysis and response
- **Health Report**: Summary of namespace health; includes pod status, resource usage, and warnings
- **Optimization Suggestion**: Recommendation for improving deployment configuration; includes current state, recommended change, and expected benefit
- **Error Reference Entry**: Documented common error with causes and fixes; organized by error type/message

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Operators can diagnose common pod failures in under 60 seconds using AI tools (vs 5+ minutes manually parsing logs/events)
- **SC-002**: Natural language queries generate correct kubectl commands at least 90% of the time for common operations
- **SC-003**: Health analysis identifies 100% of missing best practices (resource limits, probes) in test deployments
- **SC-004**: Optimization suggestions reduce resource overprovisioning by at least 20% when applied
- **SC-005**: Common errors reference covers at least 10 distinct error types with verified fixes
- **SC-006**: All AI tool interactions are documented with screenshots/logs for hackathon demonstration
- **SC-007**: Final verification checklist confirms deployment readiness with all items passing
- **SC-008**: Fallback to standard kubectl commands works when AI tools are unavailable

## kubectl-ai Example Prompts

### Pod Diagnostics

```bash
# Diagnose specific pod failure
kubectl-ai "why is the todo-backend pod crashing"

# Check for pods with issues
kubectl-ai "show me pods not running in todo-app namespace"

# Get recent errors from logs
kubectl-ai "get error logs from backend deployment in last 10 minutes"

# Check pod restart history
kubectl-ai "which pods have restarted more than twice"
```

### Resource Analysis

```bash
# Check memory usage
kubectl-ai "how much memory is todo-backend using compared to its limit"

# Find resource-hungry pods
kubectl-ai "list pods by memory consumption in todo-app namespace"

# Identify resource pressure
kubectl-ai "is there CPU or memory pressure on any nodes"
```

### Networking Diagnostics

```bash
# Test service connectivity
kubectl-ai "can todo-frontend reach todo-backend service"

# Check service endpoints
kubectl-ai "show me the endpoints for todo-backend service"

# Debug DNS resolution
kubectl-ai "test DNS resolution for todo-backend.todo-app.svc.cluster.local"
```

### Configuration Review

```bash
# List pods without resource limits
kubectl-ai "find pods without memory limits in todo-app namespace"

# Check for missing probes
kubectl-ai "which deployments are missing readiness probes"

# Verify secrets mounting
kubectl-ai "check if todo-backend has all required environment variables"
```

## kagent Usage Examples

### Cluster Health Analysis

```bash
# Full namespace analysis
kagent analyze --namespace todo-app

# Quick health check
kagent health --namespace todo-app --summary

# Resource utilization report
kagent resources --namespace todo-app
```

### Pod Diagnostics

```bash
# Diagnose specific failing pod
kagent diagnose pod/todo-backend-xxx -n todo-app

# Analyze deployment issues
kagent diagnose deployment/todo-backend -n todo-app

# Check service health
kagent diagnose service/todo-frontend -n todo-app
```

### Optimization Suggestions

```bash
# Get resource optimization recommendations
kagent optimize --namespace todo-app

# Right-sizing suggestions based on actual usage
kagent suggest --resource-sizing -n todo-app

# Security recommendations
kagent suggest --security -n todo-app
```

### Troubleshooting Workflow

```bash
# Step-by-step troubleshooting guide
kagent troubleshoot --namespace todo-app --interactive

# Generate runbook for current issues
kagent runbook --namespace todo-app --output markdown
```

## Common Errors & Fixes Table

| Error State | Symptoms | Common Causes | Diagnostic Commands | Fix Steps |
|-------------|----------|---------------|---------------------|-----------|
| **ImagePullBackOff** | Pod stuck in ImagePullBackOff | Wrong image name, private registry without auth, network issues | `kubectl describe pod <name>` - check Events | 1. Verify image name and tag 2. Check registry access 3. Add imagePullSecrets if needed |
| **CrashLoopBackOff** | Pod repeatedly crashes and restarts | App error, missing env vars, bad config, insufficient resources | `kubectl logs <pod> --previous` | 1. Check logs for error 2. Verify env vars 3. Check resource limits 4. Test locally |
| **Pending** | Pod won't schedule | Insufficient resources, node selector mismatch, PVC not bound | `kubectl describe pod <name>` - check Events | 1. Check node resources 2. Verify node selectors 3. Check PVC status |
| **OOMKilled** | Container killed, reason OOMKilled | Memory limit exceeded | `kubectl describe pod <name>` - check Last State | 1. Increase memory limit 2. Fix memory leak 3. Profile application |
| **CreateContainerConfigError** | Pod stuck in CreateContainerConfigError | Missing ConfigMap or Secret | `kubectl describe pod <name>` - check Events | 1. Verify secret exists 2. Check secret key names 3. Create missing resources |
| **ErrImageNeverPull** | Pod fails with ErrImageNeverPull | imagePullPolicy: Never but image not local | `kubectl describe pod <name>` | 1. Build image locally 2. Change imagePullPolicy 3. Use correct image tag |
| **Evicted** | Pod evicted from node | Node resource pressure | `kubectl describe pod <name>` | 1. Check node conditions 2. Reduce resource usage 3. Add pod priority |
| **ContainerCreating (stuck)** | Pod stuck in ContainerCreating | Volume mount issues, slow image pull | `kubectl describe pod <name>` | 1. Check PVC status 2. Verify volume mounts 3. Check image pull progress |
| **Terminating (stuck)** | Pod stuck in Terminating | Finalizers blocking, graceful shutdown timeout | `kubectl get pod <name> -o yaml` | 1. Check finalizers 2. Force delete if safe 3. Fix preStop hooks |
| **Back-off restarting** | Service unavailable, frequent restarts | Probe failures, resource exhaustion | `kubectl logs <pod>`, `kubectl top pod` | 1. Adjust probe settings 2. Increase resources 3. Fix application issues |

## Final Verification Checklist

### Deployment Health

- [ ] All pods in `Running` state with `1/1` ready
- [ ] No pods in `CrashLoopBackOff`, `Pending`, or `Error` state
- [ ] All deployments have desired replica count available
- [ ] No recent pod restarts (last 10 minutes)

### Configuration Compliance

- [ ] All pods have resource requests and limits defined
- [ ] All deployments have readiness probes configured
- [ ] All deployments have liveness probes configured
- [ ] Secrets are properly mounted (not plaintext in manifests)

### Connectivity Verification

- [ ] Frontend service accessible via minikube service or port-forward
- [ ] Frontend can reach backend service
- [ ] Backend can reach external services (Neon DB, Gemini API)
- [ ] Health endpoints return 200 OK

### AI Tools Documentation

- [ ] At least 5 kubectl-ai commands used and documented
- [ ] kagent health analysis run and output captured
- [ ] At least one troubleshooting scenario demonstrated with AI tools
- [ ] Screenshots or logs saved for hackathon demonstration

### Functional Verification

- [ ] Chat UI loads in browser
- [ ] User can send messages and receive AI responses
- [ ] Task creation via chat works (creates in database)
- [ ] Task listing via chat works (reads from database)
- [ ] Complete user flow (create, list, complete, delete task) works

## Assumptions

- kubectl-ai and kagent are installed and configured on the operator's machine
- Minikube cluster is running with application deployed (from Chunks A-D)
- Operator has basic familiarity with kubectl commands
- AI tools have network access for inference (if cloud-based)
- Standard kubectl serves as fallback when AI tools unavailable
