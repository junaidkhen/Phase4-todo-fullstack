# Implementation Plan: Minikube Cluster Setup & Management (Chunk C)

**Branch**: `013-minikube-cluster-setup` | **Date**: 2026-01-31 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/013-minikube-cluster-setup/spec.md`
**Skill Demonstrated**: 4. Local Cluster Management (Minikube + Resource Tuning)

## Summary

Set up and configure a local Minikube Kubernetes cluster with adequate resources, essential addons, and verified health status to host the Todo AI Chatbot application. This plan includes resource tuning for typical development machines, addon enablement, and comprehensive troubleshooting guidance optimized for local environments including Karachi/Pakistan region considerations.

## Technical Context

**Language/Version**: Minikube v1.32+, Kubernetes stable (v1.28+)
**Primary Dependencies**: Docker Desktop, kubectl, Minikube CLI
**Storage**: External Neon PostgreSQL (no local PVCs required)
**Testing**: kubectl commands, minikube status, verification checklist
**Target Platform**: Local development machine (WSL2/Linux/macOS)
**Project Type**: Infrastructure setup (cluster management)
**Performance Goals**: Cluster start < 5 min, pod ready < 30 sec
**Constraints**: 8GB+ RAM machine, 2+ CPU cores, stable internet
**Scale/Scope**: Single-node local cluster, 2 deployments (frontend + backend)

## Constitution Check

*GATE: Must pass before implementation. Per Phase IV Constitution.*

| Principle | Compliance | Evidence |
|-----------|------------|----------|
| I. Spec-Driven Development | PASS | This plan derived from approved spec.md |
| II. AI-Assisted DevOps First | PASS | Minikube troubleshooting agent documented |
| III. Stateless Container Design | PASS | No PVCs, external DB only |
| IV. Security Through Secrets | PASS | K8s Secrets created post-cluster setup |
| V. Resource-Efficient | PASS | Tuned for 4GB Minikube on 8GB machine |
| VI. Production-Ready Config | PASS | Metrics-server for monitoring, ingress enabled |
| VII. Iterative Refinement | PASS | Verification checklist before deployment |

## Project Structure

### Documentation (this feature)

```text
specs/013-minikube-cluster-setup/
├── spec.md              # Feature specification (exists)
├── plan.md              # This file
├── research.md          # Phase 0 research (below)
├── checklists/          # Validation checklists (exists)
└── tasks.md             # Phase 2 output (/sp.tasks command)
```

### Source Code (repository root)

```text
# No new source files created - this is infrastructure setup
# Commands documented here are executed in the terminal

scripts/                    # Optional helper scripts
└── setup-minikube.sh      # (Optional) Automated setup script
```

---

# Chunk C Implementation Plan

## Phase 0: Prerequisites & Installation Check

### Step 1: Verify Docker Desktop Installation

**Description**: Ensure Docker Desktop is installed and running, which is required for the Docker driver.

**Actions**:
```bash
# 1.1 Check Docker is installed
docker --version
# Expected: Docker version 24.x.x or later

# 1.2 Verify Docker daemon is running
docker info | head -10
# Expected: Server version, storage driver info

# 1.3 Check Docker can run containers
docker run --rm hello-world
# Expected: "Hello from Docker!" message
```

**Verification**: Docker responds, daemon is running, test container works.

**Troubleshooting (Karachi/PK Environment)**:
- If Docker Desktop slow to start: Increase startup wait time, disable unnecessary WSL2 features
- If download slow: Configure Docker Hub mirrors or use local caching proxy
- WSL2 users: Ensure WSL2 backend is enabled in Docker Desktop settings

---

### Step 2: Verify Minikube Installation

**Description**: Ensure Minikube CLI is installed and accessible.

**Actions**:
```bash
# 2.1 Check Minikube is installed
minikube version
# Expected: minikube version: v1.32.x or later

# 2.2 Check kubectl is available (bundled or separate)
kubectl version --client
# Expected: Client Version: v1.28.x or later
```

**Installation (if missing)**:
```bash
# Linux/WSL2
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# macOS (Homebrew)
brew install minikube

# Windows (Chocolatey)
choco install minikube
```

**Verification**: Both `minikube version` and `kubectl version --client` succeed.

---

### Step 3: Check System Resources

**Description**: Verify the machine has sufficient resources to run Minikube.

**Actions**:
```bash
# 3.1 Check available RAM (Linux/WSL2)
free -h
# Expected: Total > 8GB, Available > 4GB

# 3.2 Check CPU cores
nproc
# Expected: 2 or more

# 3.3 Check available disk space
df -h /
# Expected: At least 20GB available

# 3.4 For Windows/macOS, check Docker Desktop resource allocation
# Docker Desktop → Settings → Resources → Check Memory/CPU limits
```

**Resource Guidelines**:
| Machine RAM | Recommended Minikube Memory | Notes |
|-------------|----------------------------|-------|
| 8GB | 4096MB (minimum) | Host may be sluggish |
| 16GB | 6144MB | Comfortable development |
| 32GB+ | 8192MB | Plenty of headroom |

---

## Phase 1: Cluster Startup with Optimal Configuration

### Step 4: Delete Any Existing Cluster (Fresh Start)

**Description**: Remove any stale cluster state to ensure clean setup.

**Actions**:
```bash
# 4.1 Check for existing cluster
minikube status
# If cluster exists, decide whether to keep or delete

# 4.2 Delete existing cluster (if needed)
minikube delete

# 4.3 Verify cleanup
ls -la ~/.minikube/
# Old profiles should be removed
```

**When to Delete**:
- Cluster is in broken state
- Resource settings need to change
- Fresh setup for hackathon demonstration
- After Minikube or Docker update

---

### Step 5: Start Minikube with Optimal Flags

**Description**: Start the cluster with tuned resources for the Todo Chatbot application.

**Actions**:
```bash
# 5.1 Start Minikube with recommended settings
minikube start \
  --cpus=2 \
  --memory=4096 \
  --driver=docker \
  --kubernetes-version=stable

# 5.2 Expected output (abbreviated):
# 😄  minikube v1.32.0 on Ubuntu 22.04
# ✨  Using the docker driver based on user configuration
# 👍  Starting control plane node minikube in cluster minikube
# 🐳  Preparing Kubernetes v1.28.x on Docker 24.x.x ...
# 🔎  Verifying Kubernetes components...
# 🌟  Enabled addons: storage-provisioner, default-storageclass
# 🏄  Done! kubectl is now configured to use "minikube" cluster

# 5.3 Verify startup
minikube status
# Expected:
# minikube
# type: Control Plane
# host: Running
# kubelet: Running
# apiserver: Running
# kubeconfig: Configured
```

**Flag Explanation**:
| Flag | Value | Purpose |
|------|-------|---------|
| `--cpus` | 2 | Minimum for stable operation |
| `--memory` | 4096 | 4GB for backend + frontend pods |
| `--driver` | docker | Most compatible across platforms |
| `--kubernetes-version` | stable | Use latest stable K8s version |

**Karachi/PK Region Considerations**:
- Startup may take longer due to image downloads
- First run downloads ~1GB of images
- Subsequent starts use cached images (faster)
- If timeout occurs, increase timeout: `--wait-timeout=10m`

---

### Step 6: Verify kubectl Context

**Description**: Confirm kubectl is configured to use the Minikube cluster.

**Actions**:
```bash
# 6.1 Check current context
kubectl config current-context
# Expected: minikube

# 6.2 View cluster info
kubectl cluster-info
# Expected:
# Kubernetes control plane is running at https://127.0.0.1:xxxxx
# CoreDNS is running at https://127.0.0.1:xxxxx/api/v1/...

# 6.3 List nodes
kubectl get nodes
# Expected:
# NAME       STATUS   ROLES           AGE   VERSION
# minikube   Ready    control-plane   xxm   v1.28.x
```

**Verification**: Context is "minikube", node is "Ready".

---

## Phase 2: Enable Required Addons

### Step 7: Enable Ingress Controller

**Description**: Enable the NGINX Ingress Controller for HTTP routing.

**Actions**:
```bash
# 7.1 Enable ingress addon
minikube addons enable ingress

# 7.2 Wait for ingress controller pod to be ready
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=90s

# 7.3 Verify ingress controller is running
kubectl get pods -n ingress-nginx
# Expected:
# NAME                                        READY   STATUS    RESTARTS   AGE
# ingress-nginx-controller-xxxxxx             1/1     Running   0          xxs
```

**Verification**: Ingress controller pod is `1/1 Running`.

---

### Step 8: Enable Metrics Server

**Description**: Enable metrics-server for resource monitoring via `kubectl top`.

**Actions**:
```bash
# 8.1 Enable metrics-server addon
minikube addons enable metrics-server

# 8.2 Wait for metrics-server to be ready
kubectl wait --namespace kube-system \
  --for=condition=ready pod \
  --selector=k8s-app=metrics-server \
  --timeout=90s

# 8.3 Verify metrics-server is running
kubectl get pods -n kube-system | grep metrics
# Expected:
# metrics-server-xxxxxx    1/1     Running   0          xxs

# 8.4 Test metrics (may take 60s for first data)
sleep 60
kubectl top nodes
# Expected:
# NAME       CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
# minikube   xxx          xx%    xxxMi           xx%
```

**Verification**: `kubectl top nodes` returns resource data.

---

### Step 9: Verify All Addons

**Description**: Confirm all required addons are enabled and functional.

**Actions**:
```bash
# 9.1 List enabled addons
minikube addons list | grep -E "enabled|ingress|metrics"
# Expected:
# | ingress                     | minikube | enabled ✅   |
# | metrics-server              | minikube | enabled ✅   |

# 9.2 Check all kube-system pods
kubectl get pods -n kube-system
# All pods should be Running (not Pending or CrashLoopBackOff)
```

---

## Phase 3: Cluster Health Verification

### Step 10: Run Full Health Check

**Description**: Execute comprehensive cluster health verification.

**Actions**:
```bash
# 10.1 Check cluster status
minikube status
# All components should show Running/Configured

# 10.2 Check node status
kubectl get nodes -o wide
# Node should be Ready

# 10.3 Check all system pods
kubectl get pods -n kube-system
# All pods should be Running

# 10.4 Check component statuses
kubectl get componentstatuses 2>/dev/null || echo "componentstatuses deprecated, checking pods instead"

# 10.5 Check events for any warnings
kubectl get events -n kube-system --sort-by='.lastTimestamp' | tail -10
# Look for any Warning events

# 10.6 Test pod creation
kubectl run health-check --image=nginx --restart=Never
kubectl wait --for=condition=ready pod/health-check --timeout=60s
kubectl delete pod health-check
echo "Health check pod created and deleted successfully"
```

**Verification**: All checks pass, test pod runs successfully.

---

### Step 11: Check Resource Availability

**Description**: Verify sufficient resources are available for deployments.

**Actions**:
```bash
# 11.1 Check node capacity and allocatable resources
kubectl describe node minikube | grep -A 10 "Capacity:"
kubectl describe node minikube | grep -A 10 "Allocatable:"

# 11.2 Check current resource usage
kubectl top nodes
kubectl top pods -A

# 11.3 Verify enough headroom for our pods
# Backend: 256Mi-512Mi memory, 250m-500m CPU
# Frontend: 128Mi-256Mi memory, 100m-250m CPU
# Total needed: ~768Mi memory, 350m CPU minimum

# 11.4 Calculate available resources
kubectl describe node minikube | grep -E "(cpu|memory)" | head -10
```

**Expected Resources** (4GB Minikube):
| Resource | Capacity | Allocatable | After System Pods |
|----------|----------|-------------|-------------------|
| CPU | 2 | ~1.9 | ~1.5 available |
| Memory | 4Gi | ~3.8Gi | ~3Gi available |

---

## Phase 4: Docker Environment Configuration

### Step 12: Configure Minikube Docker Environment

**Description**: Set up shell to use Minikube's Docker daemon for building images.

**Actions**:
```bash
# 12.1 Get Docker environment variables
minikube docker-env
# Shows export commands needed

# 12.2 Configure current shell
eval $(minikube docker-env)

# 12.3 Verify we're using Minikube's Docker
docker images | grep -E "k8s.gcr.io|registry.k8s.io"
# Should see Kubernetes system images

# 12.4 Build test image (optional)
echo "FROM nginx:alpine" | docker build -t test-local:v1 -
docker images | grep test-local
# Should see test-local:v1

# 12.5 Clean up test image
docker rmi test-local:v1
```

**Verification**: Docker images shows Kubernetes system images.

**Important Notes**:
- `eval $(minikube docker-env)` is session-specific (need to run in each new terminal)
- Add to shell profile for persistence:
  ```bash
  echo 'eval $(minikube docker-env)' >> ~/.bashrc
  ```
- Reset to host Docker: `eval $(minikube docker-env -u)`

---

## Phase 5: Service Access Verification

### Step 13: Test Service Access

**Description**: Verify services can be accessed from host browser.

**Actions**:
```bash
# 13.1 Create test service
kubectl create deployment test-web --image=nginx
kubectl expose deployment test-web --port=80 --type=NodePort

# 13.2 Get service URL
minikube service test-web --url
# Returns URL like http://192.168.49.2:xxxxx

# 13.3 Open in browser
minikube service test-web
# Opens default browser with nginx welcome page

# 13.4 Alternative: Use port-forward
kubectl port-forward svc/test-web 8080:80 &
curl http://localhost:8080
# Returns nginx HTML

# 13.5 Clean up
kubectl delete deployment test-web
kubectl delete service test-web
```

**Verification**: Browser opens with nginx page, curl returns HTML.

---

## Phase 6: Resource Monitoring Setup

### Step 14: Configure Resource Monitoring

**Description**: Set up and verify resource monitoring capabilities.

**Actions**:
```bash
# 14.1 Check metrics-server is collecting data
kubectl top nodes
# Should show CPU and memory usage

# 14.2 Check pod resource usage (after deploying test pod)
kubectl run stress-test --image=nginx --restart=Never
sleep 10
kubectl top pods
kubectl delete pod stress-test

# 14.3 Set up resource monitoring alias (optional)
echo 'alias k8s-resources="kubectl top nodes && echo && kubectl top pods -A"' >> ~/.bashrc

# 14.4 View node resource allocation
kubectl describe node minikube | grep -A 20 "Allocated resources"
```

**Verification**: `kubectl top` commands return resource data.

---

## Phase 7: Troubleshooting Reference

### Common Issues & Fixes

| Issue | Symptom | Diagnosis | Fix |
|-------|---------|-----------|-----|
| **Docker not running** | "Cannot connect to Docker daemon" | `docker info` fails | Start Docker Desktop, wait 30s |
| **Insufficient memory** | Pods stuck in Pending | `kubectl describe pod` shows resource constraint | Increase `--memory` flag, delete and restart |
| **Stale cluster state** | Random errors, inconsistent behavior | Cluster worked before, now fails | `minikube delete && minikube start` |
| **Image pull failure** | ImagePullBackOff status | `kubectl describe pod` shows pull error | Check internet, use `eval $(minikube docker-env)` |
| **Addon not starting** | Addon pod CrashLoopBackOff | `kubectl logs -n kube-system <pod>` | Delete cluster, increase resources, retry |
| **Service not accessible** | Connection refused in browser | `minikube service list` shows no URL | Check service type, use `minikube tunnel` |
| **Slow image downloads** | Timeout during start | Network latency (Karachi/PK) | Increase timeout: `--wait-timeout=10m` |
| **WSL2 networking issues** | Cannot reach minikube IP | `ping $(minikube ip)` fails | Use `minikube tunnel` or port-forward |
| **Disk space full** | Cluster won't start | `df -h` shows full disk | Clean Docker: `docker system prune -a` |
| **Node NotReady** | kubectl get nodes shows NotReady | `kubectl describe node minikube` | Check memory/CPU pressure, restart cluster |

### Karachi/PK Region Specific Issues

| Issue | Cause | Fix |
|-------|-------|-----|
| Slow addon downloads | High latency to cloud registries | Use `--image-mirror-country=cn` or local cache |
| Startup timeout | Large image downloads | `--wait-timeout=15m` on first run |
| Intermittent connectivity | Network instability | Retry commands, check VPN if used |
| Docker Hub rate limits | Unauthenticated pulls limited | `docker login` with free Docker Hub account |

---

## Verification Checklist

### Pre-Deployment Verification

Run these commands and verify expected output before proceeding to Chunk D.

```bash
#!/bin/bash
# save as verify-cluster.sh

echo "=== Minikube Cluster Verification ==="

echo -e "\n[1/10] Checking minikube status..."
minikube status | grep -E "host|kubelet|apiserver" || echo "FAIL"

echo -e "\n[2/10] Checking node readiness..."
kubectl get nodes | grep -E "Ready" || echo "FAIL"

echo -e "\n[3/10] Checking system pods..."
kubectl get pods -n kube-system | grep -v Running | grep -v NAMESPACE && echo "FAIL: Some pods not running" || echo "PASS"

echo -e "\n[4/10] Checking ingress addon..."
minikube addons list | grep ingress | grep enabled || echo "FAIL"

echo -e "\n[5/10] Checking metrics-server..."
minikube addons list | grep metrics-server | grep enabled || echo "FAIL"

echo -e "\n[6/10] Checking resource metrics..."
kubectl top nodes 2>/dev/null || echo "FAIL: metrics not available yet"

echo -e "\n[7/10] Checking Docker environment..."
docker images | grep -q "registry.k8s.io" && echo "PASS" || echo "FAIL: Run eval \$(minikube docker-env)"

echo -e "\n[8/10] Checking kubectl context..."
kubectl config current-context | grep -q minikube && echo "PASS" || echo "FAIL"

echo -e "\n[9/10] Checking cluster info..."
kubectl cluster-info | head -1 || echo "FAIL"

echo -e "\n[10/10] Testing pod creation..."
kubectl run verify-test --image=nginx --restart=Never 2>/dev/null
sleep 5
kubectl get pod verify-test | grep Running && echo "PASS" || echo "FAIL"
kubectl delete pod verify-test 2>/dev/null

echo -e "\n=== Verification Complete ==="
```

### Checklist Summary

- [ ] Docker Desktop running
- [ ] Minikube started with 2 CPUs, 4GB memory
- [ ] Node status: Ready
- [ ] All kube-system pods: Running
- [ ] Ingress addon: enabled
- [ ] Metrics-server addon: enabled
- [ ] `kubectl top nodes` returns data
- [ ] Docker environment configured (`eval $(minikube docker-env)`)
- [ ] kubectl context is "minikube"
- [ ] Test pod runs successfully
- [ ] Services accessible via `minikube service`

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
3. Run verification checklist before proceeding
4. Build Docker images in Minikube's Docker (from Chunk A)
5. Proceed to Chunk D: Helm Deployment once cluster is verified
