# Kubernetes Troubleshooting Guide

**Feature**: AIOps Troubleshooting & Optimization (Chunk E)
**Phase**: IV (Local Kubernetes Deployment)
**Skill Demonstrated**: 3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)
**Date**: 2026-02-01

## Overview

This guide documents AI-assisted and fallback troubleshooting procedures for common Kubernetes pod failures. All scenarios were tested on the Todo AI Chatbot application deployed in the `todo-app` namespace.

## Quick Diagnosis Commands

| Error State | Quick Check Command |
|-------------|-------------------|
| CrashLoopBackOff | `kubectl logs <pod> --previous -n todo-app` |
| Pending | `kubectl describe pod <pod> -n todo-app \| grep -A 10 Events` |
| OOMKilled | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Last State"` |
| ImagePullBackOff | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Failed"` |

## AI-Assisted Diagnosis (kubectl-ai)

### Prerequisites

```bash
# Verify kubectl-ai is installed
which kubectl-ai

# Set API key (kubectl-ai supports Gemini)
export GEMINI_API_KEY="your-gemini-api-key"

# Test connectivity
kubectl-ai "list all pods in todo-app namespace"
```

### kubectl-ai Example Prompts

```bash
# General diagnosis
kubectl-ai "why is my pod crashing in todo-app namespace"
kubectl-ai "show pods not running in todo-app"
kubectl-ai "get error logs from todo-backend"

# Specific failure types
kubectl-ai "why is crash-test pod in CrashLoopBackOff"
kubectl-ai "why is pending-test not starting"
kubectl-ai "why was oom-test killed"
kubectl-ai "why can't imagepull-test pull its image"
```

---

## Failure Scenario 1: CrashLoopBackOff

### Symptoms
- Pod STATUS shows `CrashLoopBackOff`
- Pod restarts repeatedly
- READY column shows `0/1`

### Common Causes
1. Application error (check logs)
2. Missing environment variables
3. Incorrect command/entrypoint
4. Insufficient resources

### Diagnosis

**AI-Assisted (kubectl-ai)**:
```bash
kubectl-ai "why is crash-test pod crashing in todo-app namespace"
kubectl-ai "get the last error from crash-test pod"
```

**Fallback (standard kubectl)**:
```bash
# Check pod status
kubectl get pods -n todo-app crash-test

# View previous container logs
kubectl logs crash-test -n todo-app --previous

# Check events
kubectl describe pod crash-test -n todo-app | grep -A 15 "Events:"
```

### Example Output
```
Name:             crash-test
State:            Waiting
  Reason:         CrashLoopBackOff
Last State:       Terminated
  Reason:         Error
  Exit Code:      1
Events:
  Warning  BackOff  17s (x5 over 60s)  kubelet  Back-off restarting failed container
```

### Resolution Steps
1. Check logs for error message: `kubectl logs <pod> --previous`
2. Verify all required env vars are set
3. Check resource limits are adequate
4. Test container locally: `docker run --rm <image>`

---

## Failure Scenario 2: Pending

### Symptoms
- Pod STATUS shows `Pending`
- Pod never gets scheduled to a node
- No IP assigned

### Common Causes
1. Insufficient cluster resources (CPU/memory)
2. Node selector mismatch
3. Unbound PersistentVolumeClaim
4. Node taints without tolerations

### Diagnosis

**AI-Assisted (kubectl-ai)**:
```bash
kubectl-ai "why is pending-test not starting in todo-app"
kubectl-ai "show me scheduling issues in todo-app namespace"
```

**Fallback (standard kubectl)**:
```bash
# Check pod status
kubectl get pods -n todo-app pending-test

# Check events for scheduling issues
kubectl describe pod pending-test -n todo-app | grep -A 10 "Events:"

# Check node resources
kubectl describe nodes | grep -A 10 Allocatable
```

### Example Output
```
Events:
  Warning  FailedScheduling  80s  default-scheduler
    0/1 nodes are available: 1 Insufficient cpu, 1 Insufficient memory.
```

### Resolution Steps
1. Reduce resource requests in pod spec
2. Increase cluster capacity: `minikube start --cpus=4 --memory=8192`
3. Check node selectors match available nodes
4. Verify PVCs are bound if using persistent storage

---

## Failure Scenario 3: OOMKilled

### Symptoms
- Pod STATUS shows `OOMKilled`
- Container terminates unexpectedly
- Restart count increases

### Common Causes
1. Memory limit set too low
2. Memory leak in application
3. Unexpected memory spike

### Diagnosis

**AI-Assisted (kubectl-ai)**:
```bash
kubectl-ai "why was oom-test killed in todo-app"
kubectl-ai "how much memory was oom-test using before crash"
```

**Fallback (standard kubectl)**:
```bash
# Check pod status
kubectl get pods -n todo-app oom-test

# Check last state
kubectl describe pod oom-test -n todo-app | grep -A 5 "Last State"

# Check resource usage before crash (if metrics available)
kubectl top pods -n todo-app
```

### Example Output
```
State:          Terminated
  Reason:       OOMKilled
  Exit Code:    1
```

### Resolution Steps
1. Increase memory limit in deployment spec
2. Profile application for memory leaks
3. Add memory request equal to expected usage
4. Monitor memory usage: `kubectl top pods -n todo-app`

---

## Failure Scenario 4: ImagePullBackOff

### Symptoms
- Pod STATUS shows `ImagePullBackOff` or `ErrImagePull`
- Container never starts
- Events show pull failures

### Common Causes
1. Incorrect image name or tag
2. Private registry without credentials
3. Network issues reaching registry
4. Image doesn't exist

### Diagnosis

**AI-Assisted (kubectl-ai)**:
```bash
kubectl-ai "why can't imagepull-test pull its image in todo-app"
kubectl-ai "check image pull status for pods in todo-app"
```

**Fallback (standard kubectl)**:
```bash
# Check pod status
kubectl get pods -n todo-app imagepull-test

# Check events
kubectl describe pod imagepull-test -n todo-app | grep -A 10 "Events:"
```

### Example Output
```
Events:
  Warning  Failed   24s  kubelet
    Failed to pull image "nonexistent:v999": Error response from daemon:
    pull access denied, repository does not exist or may require 'docker login'
  Warning  Failed   24s  kubelet  Error: ErrImagePull
  Normal   BackOff  44s  kubelet  Back-off pulling image "nonexistent:v999"
```

### Resolution Steps
1. Verify image name and tag exist: `docker pull <image>:<tag>`
2. For Minikube local images: `eval $(minikube docker-env) && docker build`
3. Add imagePullSecrets for private registries
4. Check network connectivity to registry

---

## Fallback Health Check Scripts

When kubectl-ai is unavailable, use these scripts:

### Quick Health Check
```bash
./scripts/aiops/health-check.sh todo-app
```

### Comprehensive Health Report
```bash
./scripts/aiops/health-report.sh todo-app
./scripts/aiops/health-report.sh todo-app --output health-report.txt
```

### Script Locations
- `scripts/aiops/health-check.sh` - Quick namespace health verification
- `scripts/aiops/health-report.sh` - Detailed health analysis (kagent alternative)

---

## Verification Checklist

After troubleshooting, verify the deployment is healthy:

```bash
# All pods running
kubectl get pods -n todo-app
# Expected: All pods 1/1 Running

# No error states
kubectl get pods -n todo-app | grep -E "CrashLoopBackOff|Pending|Error|ImagePullBackOff"
# Expected: No output

# No recent restarts
kubectl get pods -n todo-app -o jsonpath='{range .items[*]}{.metadata.name}: {.status.containerStatuses[0].restartCount}{"\n"}{end}'
# Expected: 0 restarts for all pods

# Health check passes
./scripts/aiops/health-check.sh todo-app
# Expected: OVERALL STATUS: HEALTHY
```

---

## Additional Resources

- [AI Tools Status](./AI-TOOLS-STATUS.md) - Tool availability and configuration
- [AIOps Demo Script](./AIOPS-DEMO.md) - Demonstration walkthrough
- [Error Reference](../specs/015-aiops-troubleshooting/error-reference.md) - Complete error catalog
