# Kubernetes Error Reference Guide

**Feature**: AIOps Troubleshooting & Optimization (Chunk E)
**Phase**: IV (Local Kubernetes Deployment)
**Version**: 1.0.0
**Date**: 2026-02-01

## Overview

This reference guide provides comprehensive documentation for 10+ common Kubernetes error types, including symptoms, causes, diagnostic commands, and step-by-step fixes. Use this as an offline troubleshooting resource when AI tools are unavailable.

---

## Quick Diagnosis Commands

| Error State | Quick Check Command |
|-------------|-------------------|
| CrashLoopBackOff | `kubectl logs <pod> --previous -n todo-app` |
| Pending | `kubectl describe pod <pod> -n todo-app \| grep -A 10 Events` |
| OOMKilled | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Last State"` |
| ImagePullBackOff | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Failed"` |
| CreateContainerConfigError | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Error"` |
| Evicted | `kubectl describe pod <pod> -n todo-app \| grep -A 5 "Status"` |
| Terminating (stuck) | `kubectl get pod <pod> -n todo-app -o yaml \| grep finalizers` |
| ContainerCreating (stuck) | `kubectl describe pod <pod> -n todo-app \| grep -A 10 Events` |
| Back-off restarting | `kubectl logs <pod> -n todo-app && kubectl top pod <pod>` |
| ErrImageNeverPull | `kubectl describe pod <pod> -n todo-app \| grep imagePullPolicy` |

---

## 1. ImagePullBackOff

### Symptoms
- Pod STATUS shows `ImagePullBackOff` or `ErrImagePull`
- Container never starts
- Events show "Failed to pull image" messages

### Common Causes
1. **Incorrect image name or tag**: Typo in image name, non-existent tag
2. **Private registry without auth**: Missing imagePullSecrets
3. **Network issues**: Cannot reach container registry
4. **Image doesn't exist**: Deleted or never pushed

### Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app | grep ImagePullBackOff

# Get detailed events
kubectl describe pod <pod-name> -n todo-app | grep -A 10 "Events:"

# Check image name in spec
kubectl get pod <pod-name> -n todo-app -o jsonpath='{.spec.containers[*].image}'

# kubectl-ai (when available)
kubectl-ai "why can't <pod-name> pull its image in todo-app"
```

### Fix Steps
1. **Verify image exists**: `docker pull <image>:<tag>`
2. **For Minikube local images**:
   ```bash
   eval $(minikube docker-env)
   docker build -t <image>:<tag> .
   ```
3. **Add imagePullSecrets for private registries**:
   ```yaml
   spec:
     imagePullSecrets:
     - name: registry-credentials
   ```
4. **Check network connectivity to registry**

---

## 2. CrashLoopBackOff

### Symptoms
- Pod STATUS shows `CrashLoopBackOff`
- Pod restarts repeatedly (increasing backoff delay)
- READY column shows `0/1`
- Restart count keeps incrementing

### Common Causes
1. **Application error**: Runtime exception, missing dependency
2. **Missing environment variables**: Required config not set
3. **Incorrect command/entrypoint**: Bad CMD or args
4. **Insufficient resources**: Out of memory/CPU

### Diagnosis Commands

```bash
# Check pod status and restart count
kubectl get pods -n todo-app | grep CrashLoopBackOff

# View previous container logs (most important!)
kubectl logs <pod-name> -n todo-app --previous

# Check current container logs
kubectl logs <pod-name> -n todo-app

# Get full pod description
kubectl describe pod <pod-name> -n todo-app

# Check environment variables
kubectl exec -it <pod-name> -n todo-app -- env

# kubectl-ai (when available)
kubectl-ai "why is <pod-name> crashing in todo-app namespace"
```

### Fix Steps
1. **Check logs for error message**: `kubectl logs <pod> --previous`
2. **Verify all required env vars are set**:
   ```bash
   kubectl exec -it <pod> -n todo-app -- env | grep -E "GEMINI|DATABASE"
   ```
3. **Check resource limits are adequate**:
   ```bash
   kubectl describe pod <pod> | grep -A 5 Limits
   kubectl top pod <pod> -n todo-app
   ```
4. **Test container locally**: `docker run --rm -it <image> /bin/sh`

---

## 3. OOMKilled

### Symptoms
- Pod STATUS shows `OOMKilled`
- Container terminates unexpectedly
- `Last State: Terminated, Reason: OOMKilled`
- Exit code 137

### Common Causes
1. **Memory limit too low**: Limit set below actual usage
2. **Memory leak**: Application doesn't release memory
3. **Unexpected memory spike**: Large request or data processing

### Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app | grep OOMKilled

# Check last state details
kubectl describe pod <pod-name> -n todo-app | grep -A 10 "Last State:"

# Check current memory usage (before crash)
kubectl top pods -n todo-app

# Check memory limits
kubectl get pod <pod-name> -n todo-app -o jsonpath='{.spec.containers[*].resources}'

# kubectl-ai (when available)
kubectl-ai "why was <pod-name> killed in todo-app"
```

### Fix Steps
1. **Increase memory limit** in deployment:
   ```yaml
   resources:
     limits:
       memory: "1Gi"  # Increase from previous value
   ```
2. **Profile application for memory leaks**
3. **Add memory request** equal to expected usage:
   ```yaml
   resources:
     requests:
       memory: "512Mi"
     limits:
       memory: "1Gi"
   ```
4. **Monitor memory over time**: `kubectl top pods -n todo-app`

---

## 4. Pending

### Symptoms
- Pod STATUS shows `Pending`
- Pod never gets scheduled to a node
- No IP assigned to pod
- Events show `FailedScheduling`

### Common Causes
1. **Insufficient cluster resources**: Not enough CPU/memory
2. **Node selector mismatch**: Requested nodes don't exist
3. **Unbound PVC**: PersistentVolumeClaim not bound
4. **Taints without tolerations**: Node taints blocking scheduling

### Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app | grep Pending

# Check scheduling events (most important!)
kubectl describe pod <pod-name> -n todo-app | grep -A 20 "Events:"

# Check node resources
kubectl describe nodes | grep -A 10 "Allocatable:"
kubectl describe nodes | grep -A 10 "Allocated resources:"

# Check for node selectors
kubectl get pod <pod-name> -n todo-app -o jsonpath='{.spec.nodeSelector}'

# Check PVC status if applicable
kubectl get pvc -n todo-app

# kubectl-ai (when available)
kubectl-ai "why is <pod-name> not starting in todo-app"
```

### Fix Steps
1. **Reduce resource requests**:
   ```yaml
   resources:
     requests:
       memory: "256Mi"  # Reduce if too high
       cpu: "100m"
   ```
2. **Increase cluster capacity**:
   ```bash
   minikube start --cpus=4 --memory=8192
   ```
3. **Check node selectors match available nodes**
4. **Verify PVCs are bound**: `kubectl get pvc -n todo-app`
5. **Add tolerations for node taints** if needed

---

## 5. CreateContainerConfigError

### Symptoms
- Pod STATUS shows `CreateContainerConfigError`
- Pod stuck, container never created
- Events mention missing Secret or ConfigMap

### Common Causes
1. **Missing Secret**: Referenced secret doesn't exist
2. **Missing ConfigMap**: Referenced configmap doesn't exist
3. **Incorrect key reference**: Key name doesn't match secret/configmap

### Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app | grep CreateContainerConfigError

# Get detailed error
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Error"

# List secrets in namespace
kubectl get secrets -n todo-app

# List configmaps in namespace
kubectl get configmaps -n todo-app

# kubectl-ai (when available)
kubectl-ai "what's wrong with <pod-name> configuration in todo-app"
```

### Fix Steps
1. **Create missing Secret**:
   ```bash
   kubectl create secret generic todo-secrets \
     --from-literal=GEMINI_API_KEY=<key> \
     --from-literal=DATABASE_URL=<url> \
     -n todo-app
   ```
2. **Verify key names match references** in deployment spec
3. **Check namespace matches** between resource and reference

---

## 6. Evicted

### Symptoms
- Pod STATUS shows `Evicted`
- Pod terminated due to resource pressure
- Events show eviction reason

### Common Causes
1. **Node memory pressure**: Node running low on memory
2. **Node disk pressure**: Node running low on disk space
3. **Pod exceeding resource limits**: Using more than allowed

### Diagnosis Commands

```bash
# Check evicted pods
kubectl get pods -n todo-app | grep Evicted

# Check node conditions
kubectl describe nodes | grep -A 10 "Conditions:"

# Check pod eviction reason
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Status:"

# Check node resource pressure
kubectl describe nodes | grep -E "MemoryPressure|DiskPressure"

# kubectl-ai (when available)
kubectl-ai "why was <pod-name> evicted from todo-app"
```

### Fix Steps
1. **Check node conditions**: `kubectl describe nodes | grep Pressure`
2. **Reduce resource usage** across pods
3. **Add pod priority class** for critical pods:
   ```yaml
   spec:
     priorityClassName: high-priority
   ```
4. **Clean up unused resources on node**
5. **Increase node capacity** if possible

---

## 7. Terminating (Stuck)

### Symptoms
- Pod STATUS shows `Terminating` for extended period
- Pod won't delete even after timeout
- Finalizers may be blocking deletion

### Common Causes
1. **Finalizers blocking deletion**: Custom finalizers not completing
2. **Graceful shutdown timeout**: PreStop hooks taking too long
3. **Node unavailable**: Node where pod runs is down
4. **Volume unmount issues**: Attached volumes won't detach

### Diagnosis Commands

```bash
# Check stuck terminating pods
kubectl get pods -n todo-app | grep Terminating

# Check for finalizers (common blocker)
kubectl get pod <pod-name> -n todo-app -o yaml | grep -A 5 finalizers

# Check deletion timestamp
kubectl get pod <pod-name> -n todo-app -o jsonpath='{.metadata.deletionTimestamp}'

# kubectl-ai (when available)
kubectl-ai "why is <pod-name> stuck terminating in todo-app"
```

### Fix Steps
1. **Check finalizers and remove if safe**:
   ```bash
   kubectl patch pod <pod-name> -n todo-app -p '{"metadata":{"finalizers":null}}'
   ```
2. **Force delete (use with caution)**:
   ```bash
   kubectl delete pod <pod-name> -n todo-app --grace-period=0 --force
   ```
3. **Fix preStop hooks** if they're hanging
4. **Check and fix volume issues**

---

## 8. ContainerCreating (Stuck)

### Symptoms
- Pod STATUS shows `ContainerCreating` for extended period
- Pod doesn't progress to `Running`
- Often indicates volume or image issues

### Common Causes
1. **Volume mount issues**: PVC not bound, mount failing
2. **Slow image pull**: Large image or slow network
3. **CNI issues**: Network plugin not ready
4. **Init containers stuck**: Init container not completing

### Diagnosis Commands

```bash
# Check stuck pods
kubectl get pods -n todo-app | grep ContainerCreating

# Check events for details
kubectl describe pod <pod-name> -n todo-app | grep -A 10 "Events:"

# Check PVC status
kubectl get pvc -n todo-app

# Check init container status
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Init Containers:"

# kubectl-ai (when available)
kubectl-ai "why is <pod-name> stuck creating in todo-app"
```

### Fix Steps
1. **Check PVC status**: `kubectl get pvc -n todo-app`
2. **Verify volume mounts are correct**
3. **Check image pull progress** in events
4. **Fix init containers** if stuck
5. **Check CNI plugin status** on node

---

## 9. Back-off Restarting

### Symptoms
- Events show `Back-off restarting failed container`
- Pod repeatedly crashes and restarts
- Similar to CrashLoopBackOff but may include probe failures

### Common Causes
1. **Probe failures**: Readiness or liveness probe failing
2. **Resource exhaustion**: CPU/memory limits too low
3. **Application startup issues**: Slow startup failing probes

### Diagnosis Commands

```bash
# Check pod status and restart count
kubectl get pods -n todo-app -o wide

# Check logs for errors
kubectl logs <pod-name> -n todo-app

# Check probe configuration
kubectl describe pod <pod-name> -n todo-app | grep -A 5 "Readiness:\|Liveness:"

# Check resource usage
kubectl top pod <pod-name> -n todo-app

# kubectl-ai (when available)
kubectl-ai "why is <pod-name> restarting in todo-app"
```

### Fix Steps
1. **Adjust probe settings**:
   ```yaml
   readinessProbe:
     initialDelaySeconds: 30  # Increase if slow startup
     periodSeconds: 10
     timeoutSeconds: 5
     failureThreshold: 5
   ```
2. **Increase resources** if hitting limits
3. **Fix application startup issues**
4. **Check logs for specific errors**

---

## 10. ErrImageNeverPull

### Symptoms
- Pod STATUS shows `ErrImageNeverPull`
- Container creation fails immediately
- Events show image not found locally

### Common Causes
1. **imagePullPolicy: Never** but image not local
2. **Image built on different node** than where pod scheduled
3. **Minikube docker-env not used** when building image

### Diagnosis Commands

```bash
# Check pod status
kubectl get pods -n todo-app | grep ErrImageNeverPull

# Check imagePullPolicy
kubectl get pod <pod-name> -n todo-app -o jsonpath='{.spec.containers[*].imagePullPolicy}'

# List local images (if on Minikube)
eval $(minikube docker-env) && docker images | grep <image-name>

# kubectl-ai (when available)
kubectl-ai "why can't <pod-name> find its local image in todo-app"
```

### Fix Steps
1. **Build image in correct environment**:
   ```bash
   eval $(minikube docker-env)
   docker build -t <image>:<tag> .
   ```
2. **Change imagePullPolicy** to `IfNotPresent` or `Always`:
   ```yaml
   containers:
   - name: app
     image: myapp:v1
     imagePullPolicy: IfNotPresent
   ```
3. **Use correct image tag** that exists locally
4. **Push image to registry** if using remote cluster

---

## Additional Error States

### 11. Unknown/Error

**Symptoms**: Pod in `Unknown` or generic `Error` state
**Causes**: Node communication issues, kubelet problems
**Diagnosis**: Check node status and kubelet logs
**Fix**: Restart kubelet, check node connectivity

### 12. PodInitializing

**Symptoms**: Pod stuck in `Init:X/Y` state
**Causes**: Init containers failing or slow
**Diagnosis**: `kubectl logs <pod> -c <init-container-name>`
**Fix**: Fix init container issues, check dependencies

### 13. RunContainerError

**Symptoms**: Container fails to run after creation
**Causes**: Security context issues, entrypoint errors
**Diagnosis**: Check events and container logs
**Fix**: Fix security context, validate entrypoint

---

## Verification Checklist

After fixing any issue, verify the deployment is healthy:

```bash
# All pods running
kubectl get pods -n todo-app
# Expected: All pods 1/1 Running

# No error states
kubectl get pods -n todo-app | grep -Ev "Running|Completed"
# Expected: No output (or only Completed jobs)

# No recent restarts
kubectl get pods -n todo-app -o jsonpath='{range .items[*]}{.metadata.name}: {.status.containerStatuses[0].restartCount}{"\n"}{end}'
# Expected: 0 restarts for all pods

# Run health check script
./scripts/aiops/health-check.sh todo-app
# Expected: OVERALL STATUS: HEALTHY
```

---

## References

- [Kubernetes Troubleshooting Guide](https://kubernetes.io/docs/tasks/debug/)
- [Pod Lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/)
- [AI Tools Status](../../docs/AI-TOOLS-STATUS.md)
- [TROUBLESHOOTING.md](../../docs/TROUBLESHOOTING.md)
