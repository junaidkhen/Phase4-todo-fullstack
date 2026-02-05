# Feature Specification: Minikube Cluster Setup & Management (Chunk C)

**Feature Branch**: `013-minikube-cluster-setup`
**Created**: 2026-01-30
**Status**: Draft
**Phase**: IV (Local Kubernetes Deployment)
**Input**: Prepare and manage local Kubernetes cluster with adequate resources, addons, and troubleshooting procedures.

## Overview

This specification defines the setup and management procedures for a local Minikube Kubernetes cluster. The cluster will host the Todo AI Chatbot application with properly tuned resources, essential addons enabled, and clear verification steps to ensure a healthy deployment environment.

## User Scenarios & Testing

### User Story 1 - Initial Cluster Setup (Priority: P1)

A developer needs to create a new Minikube cluster with adequate resources (CPU, memory) to run the Todo Chatbot application smoothly on their local machine.

**Why this priority**: Without a properly configured cluster, no deployment can succeed. This is the foundation for all other work.

**Independent Test**: Can be fully tested by running `minikube start` with specified flags and verifying cluster status.

**Acceptance Scenarios**:

1. **Given** Docker Desktop is running, **When** `minikube start --cpus=2 --memory=4096 --driver=docker` is executed, **Then** the cluster starts successfully within 3 minutes.

2. **Given** a new Minikube installation, **When** the cluster starts, **Then** kubectl is automatically configured to use the minikube context.

3. **Given** the cluster is running, **When** `minikube status` is executed, **Then** all components (host, kubelet, apiserver, kubeconfig) show "Running" or "Configured" status.

4. **Given** resources are specified, **When** cluster starts, **Then** the node has at least 2 CPUs and 4GB memory allocated.

---

### User Story 2 - Enable Required Addons (Priority: P1)

A developer needs to enable essential Kubernetes addons (ingress, metrics-server) that provide networking and monitoring capabilities for the application.

**Why this priority**: Addons provide critical functionality - ingress for routing, metrics-server for resource monitoring. Without them, the application cannot be properly accessed or monitored.

**Independent Test**: Can verify by listing enabled addons and testing their functionality.

**Acceptance Scenarios**:

1. **Given** the cluster is running, **When** `minikube addons enable ingress` is executed, **Then** the ingress controller pod becomes ready within 60 seconds.

2. **Given** the cluster is running, **When** `minikube addons enable metrics-server` is executed, **Then** `kubectl top nodes` returns resource usage data within 60 seconds.

3. **Given** addons are enabled, **When** `minikube addons list` is executed, **Then** ingress and metrics-server show "enabled" status.

---

### User Story 3 - Cluster Health Verification (Priority: P1)

A developer needs to verify that the cluster is healthy and ready to accept deployments before proceeding with Helm installation.

**Why this priority**: Deploying to an unhealthy cluster wastes time debugging deployment issues that are actually cluster problems. Verification must come first.

**Independent Test**: Can verify by running a series of kubectl commands and checking expected outputs.

**Acceptance Scenarios**:

1. **Given** the cluster is running, **When** `kubectl get nodes` is executed, **Then** at least one node shows "Ready" status.

2. **Given** the cluster is running, **When** `kubectl get pods -A` is executed, **Then** all system pods (kube-system namespace) are in Running state.

3. **Given** metrics-server is enabled, **When** `kubectl top nodes` is executed, **Then** CPU and memory usage percentages are displayed.

4. **Given** the cluster is healthy, **When** a test pod is created, **Then** it reaches Running state within 30 seconds.

---

### User Story 4 - Docker Environment Configuration (Priority: P2)

A developer needs to configure their shell to use Minikube's Docker daemon so that locally built images are available inside the cluster without pushing to a registry.

**Why this priority**: This enables using local images without a registry, but alternative approaches (like minikube image load) exist as fallback.

**Independent Test**: Can verify by building an image and running a pod that uses it.

**Acceptance Scenarios**:

1. **Given** the cluster is running, **When** `eval $(minikube docker-env)` is executed in the shell, **Then** `docker images` shows Minikube's internal images (k8s.gcr.io/* images).

2. **Given** Docker env is configured, **When** `docker build -t test:local .` is executed, **Then** the image is available inside Minikube without pushing.

3. **Given** an image built in Minikube's Docker, **When** a pod with `imagePullPolicy: IfNotPresent` is created, **Then** it uses the local image without pulling from registry.

---

### User Story 5 - Service Access (Priority: P2)

A developer needs to access deployed services from their browser using Minikube's service exposure capabilities.

**Why this priority**: This is essential for testing the deployed application, but comes after the cluster and deployments are working.

**Independent Test**: Can verify by deploying a simple service and accessing it via browser.

**Acceptance Scenarios**:

1. **Given** a NodePort service is deployed, **When** `minikube service <service-name>` is executed, **Then** the default browser opens with the service URL.

2. **Given** the service is running, **When** the URL is accessed, **Then** the application responds correctly.

3. **Given** multiple services exist, **When** `minikube service list` is executed, **Then** all services with their URLs are displayed.

---

### User Story 6 - Cluster Troubleshooting (Priority: P3)

A developer encountering cluster issues needs clear troubleshooting steps to diagnose and resolve common problems.

**Why this priority**: Troubleshooting is reactive - only needed when problems occur. Clear documentation reduces debugging time.

**Independent Test**: Can validate by intentionally creating issues and following troubleshooting steps.

**Acceptance Scenarios**:

1. **Given** pods are stuck in Pending state, **When** `kubectl describe pod <name>` is executed, **Then** the Events section shows the root cause (insufficient resources, image pull failure, etc.).

2. **Given** the cluster is unresponsive, **When** `minikube logs` is executed, **Then** relevant error messages are displayed for diagnosis.

3. **Given** a node is NotReady, **When** troubleshooting steps are followed, **Then** the issue can be identified (disk pressure, memory pressure, network issues).

---

### Edge Cases

- What happens when Docker Desktop is not running? → Minikube fails with clear error about Docker driver unavailable
- What happens when insufficient system resources exist? → Minikube warns and may fail to start; clear error message shown
- What happens when cluster runs out of resources during deployment? → Pods stuck in Pending; `kubectl describe` shows resource constraints
- What happens when minikube start is interrupted? → Partial state; `minikube delete` followed by fresh start resolves
- What happens when network issues prevent addon downloads? → Timeout errors; retry or use cached images

## Requirements

### Functional Requirements

#### Cluster Startup Requirements

- **FR-001**: Cluster MUST start with at least 2 CPU cores allocated
- **FR-002**: Cluster MUST start with at least 4GB (4096MB) memory allocated
- **FR-003**: Cluster MUST use Docker driver for WSL2/Linux/macOS compatibility
- **FR-004**: Cluster startup MUST complete within 5 minutes under normal conditions
- **FR-005**: kubectl context MUST be automatically configured after cluster start

#### Addon Requirements

- **FR-006**: Ingress addon MUST be enabled for service routing
- **FR-007**: Metrics-server addon MUST be enabled for resource monitoring
- **FR-008**: Both addons MUST be functional (pods in Running state) within 2 minutes of enabling
- **FR-009**: Addon status MUST be verifiable via `minikube addons list`

#### Verification Requirements

- **FR-010**: Cluster health MUST be verifiable via `minikube status`
- **FR-011**: Node status MUST be verifiable via `kubectl get nodes`
- **FR-012**: System pod health MUST be verifiable via `kubectl get pods -n kube-system`
- **FR-013**: Resource usage MUST be viewable via `kubectl top nodes` (requires metrics-server)
- **FR-014**: A verification checklist MUST be documented for pre-deployment validation

#### Docker Environment Requirements

- **FR-015**: Minikube Docker environment MUST be accessible via `minikube docker-env`
- **FR-016**: Local images built in Minikube's Docker MUST be usable in pods without registry push
- **FR-017**: ImagePullPolicy: IfNotPresent MUST work with locally built images

#### Service Access Requirements

- **FR-018**: NodePort services MUST be accessible via `minikube service <name>`
- **FR-019**: Service URLs MUST be retrievable via `minikube service list`
- **FR-020**: Services MUST be accessible from the host browser

#### Troubleshooting Requirements

- **FR-021**: Common issues MUST have documented troubleshooting steps
- **FR-022**: Cluster logs MUST be accessible via `minikube logs`
- **FR-023**: Pod events MUST be accessible via `kubectl describe pod`
- **FR-024**: Resource-related issues MUST be diagnosable via `kubectl top` and `kubectl describe`

### Key Entities

- **Minikube Cluster**: Single-node Kubernetes cluster running locally
- **Node**: Virtual machine or container running Kubernetes components
- **Addon**: Optional Kubernetes component (ingress, metrics-server)
- **Docker Daemon**: Container runtime accessible via minikube docker-env
- **Service**: Network endpoint exposing deployed applications

## Success Criteria

### Measurable Outcomes

- **SC-001**: Cluster starts successfully within 5 minutes on a machine with 8GB+ RAM
- **SC-002**: All required addons (ingress, metrics-server) are enabled and functional
- **SC-003**: `kubectl get nodes` shows 1 node in Ready state
- **SC-004**: All kube-system pods are Running (no CrashLoopBackOff or Pending)
- **SC-005**: `kubectl top nodes` returns resource metrics within 60 seconds of metrics-server enable
- **SC-006**: Local Docker images are usable in pods without external registry
- **SC-007**: Services are accessible via `minikube service` command
- **SC-008**: Troubleshooting documentation covers at least 5 common issues
- **SC-009**: Pre-deployment verification checklist has 10+ validation items
- **SC-010**: A developer can set up a working cluster in under 10 minutes following documentation

## Assumptions

1. Development machine has at least 8GB RAM total (4GB for Minikube + 4GB for host)
2. Development machine has at least 2 CPU cores available
3. Docker Desktop is installed and running (for Docker driver)
4. Internet connectivity is available for downloading addon images
5. Developer has basic familiarity with command-line interfaces
6. WSL2 is configured properly if running on Windows

## Dependencies

- Docker Desktop must be installed and running
- kubectl CLI must be installed (or will be installed with Minikube)
- Minikube CLI must be installed
- Sufficient disk space (20GB+ recommended for images)

## Out of Scope

- Multi-node cluster configuration
- Cloud provider cluster setup (EKS, GKE, AKS)
- Advanced networking (CNI plugins, network policies)
- Persistent storage configuration (PVCs for Minikube)
- Kubernetes dashboard installation
- Production cluster hardening

## Technical Notes

### Recommended Start Command

```bash
minikube start \
  --cpus=2 \
  --memory=4096 \
  --driver=docker \
  --kubernetes-version=stable
```

### Addon Enable Commands

```bash
# Enable ingress for HTTP routing
minikube addons enable ingress

# Enable metrics-server for resource monitoring
minikube addons enable metrics-server

# Optional: Enable dashboard for GUI management
minikube addons enable dashboard
```

### Verification Checklist

```bash
# 1. Check cluster status
minikube status

# 2. Check node readiness
kubectl get nodes

# 3. Check system pods
kubectl get pods -n kube-system

# 4. Check addon status
minikube addons list | grep -E "ingress|metrics-server"

# 5. Check resource metrics (wait 60s after enabling metrics-server)
kubectl top nodes

# 6. Test pod creation
kubectl run test --image=nginx --restart=Never
kubectl get pod test
kubectl delete pod test

# 7. Check available resources
kubectl describe node minikube | grep -A 5 "Allocatable"
```

### Common Issues & Solutions

| Issue | Symptom | Solution |
|-------|---------|----------|
| Docker not running | "Cannot connect to Docker daemon" | Start Docker Desktop |
| Insufficient memory | Cluster slow or pods Pending | Increase --memory flag |
| Stale cluster state | Random errors after restart | `minikube delete` then fresh start |
| Image pull failures | ImagePullBackOff status | Check internet; use local images |
| Addon not working | Pod in CrashLoopBackOff | Check addon logs: `kubectl logs -n kube-system <pod>` |
| Service not accessible | Connection refused | Verify service type and port mapping |

### Resource Tuning Guidelines

| Machine RAM | Minikube Memory | CPUs | Notes |
|-------------|-----------------|------|-------|
| 8GB | 4096MB | 2 | Minimum viable configuration |
| 16GB | 6144MB | 4 | Recommended for development |
| 32GB+ | 8192MB | 4-6 | Comfortable with multiple apps |

### Useful Commands Reference

```bash
# Start cluster
minikube start --cpus=2 --memory=4096 --driver=docker

# Stop cluster (preserves state)
minikube stop

# Delete cluster (clean slate)
minikube delete

# Use Minikube's Docker daemon
eval $(minikube docker-env)

# Reset to host Docker
eval $(minikube docker-env -u)

# Access service in browser
minikube service <service-name> -n <namespace>

# Get cluster IP
minikube ip

# SSH into node
minikube ssh

# View logs
minikube logs

# Dashboard (if enabled)
minikube dashboard
```
