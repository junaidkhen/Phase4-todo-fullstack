# Research: Minikube Cluster Setup & Management (Chunk C)

**Date**: 2026-01-31
**Spec**: [spec.md](./spec.md)
**Plan**: [plan.md](./plan.md)

## Research Questions Resolved

### R1: Optimal Minikube Driver Selection

**Decision**: Use Docker driver for all platforms (WSL2/Linux/macOS).

**Rationale**:
- Most compatible across Windows (WSL2), Linux, and macOS
- Docker Desktop is already a prerequisite for containerization
- Faster startup than VirtualBox or Hyper-V drivers
- Supports all required features (addons, docker-env, tunneling)
- Per Phase IV Constitution: Docker Desktop with Kubernetes integration

**Alternatives Considered**:
- VirtualBox: Rejected - slower startup, additional installation
- Hyper-V: Rejected - Windows-only, conflicts with WSL2
- Podman: Rejected - less mature Docker compatibility
- KVM2 (Linux): Rejected - not available on WSL2/macOS

---

### R2: Memory and CPU Allocation

**Decision**: 2 CPUs, 4096MB memory as default; scale based on host resources.

**Rationale**:
- Backend pod needs 256-512Mi, Frontend needs 128-256Mi
- System pods (kube-system) consume ~500Mi-1Gi
- Total cluster needs: ~1.5-2Gi for pods + system overhead
- 4GB provides comfortable headroom
- 2 CPUs ensures smooth scheduling

**Resource Allocation Table**:
| Host RAM | Minikube Memory | Minikube CPUs | Notes |
|----------|-----------------|---------------|-------|
| 8GB | 4096MB | 2 | Minimum viable |
| 16GB | 6144MB | 4 | Recommended |
| 32GB+ | 8192MB | 4-6 | Comfortable |

**Alternatives Considered**:
- 2GB memory: Rejected - insufficient for system + app pods
- 4 CPUs default: Rejected - may not be available on 2-core machines
- Auto-detection: Rejected - explicit flags ensure consistent behavior

---

### R3: Required Addons

**Decision**: Enable `ingress` and `metrics-server` addons.

**Rationale**:
- **Ingress**: Required per spec for HTTP routing (FR-006)
- **Metrics-server**: Required for `kubectl top` resource monitoring (FR-007)
- Both are lightweight and start quickly
- Per Constitution Principle VI: Production-Ready Configuration

**Addons NOT Enabled**:
| Addon | Reason for Exclusion |
|-------|---------------------|
| dashboard | Optional per spec, adds complexity |
| istio | Out of scope (service mesh) |
| registry | Using Minikube's Docker directly |
| metallb | NodePort sufficient for local |

**Alternatives Considered**:
- No addons: Rejected - missing core functionality
- All addons: Rejected - wastes resources, slows startup

---

### R4: Kubernetes Version Strategy

**Decision**: Use `--kubernetes-version=stable` for latest stable version.

**Rationale**:
- Stable version ensures bug fixes and security patches
- Compatible with Helm 3.x charts
- Matches production K8s patterns
- Minikube handles version installation automatically

**Alternatives Considered**:
- Specific version (e.g., v1.28.0): Rejected - requires manual updates
- Latest (unstable): Rejected - may have breaking changes

---

### R5: Karachi/PK Region Considerations

**Decision**: Document network-specific workarounds and increased timeouts.

**Issues Identified**:
1. High latency to gcr.io/registry.k8s.io registries
2. Docker Hub rate limits (unauthenticated)
3. Intermittent connectivity during large downloads
4. First-run downloads can take 15+ minutes

**Mitigations**:
| Issue | Mitigation |
|-------|------------|
| Slow downloads | `--wait-timeout=15m` on first run |
| Rate limits | `docker login` with free Docker Hub account |
| Connectivity | Retry commands, check VPN stability |
| Caching | Avoid `minikube delete` unless necessary (preserves images) |

**Alternatives Considered**:
- Mirror registries in China: Rejected - may not be faster from Pakistan
- Local registry cache: Rejected - adds complexity for hackathon

---

### R6: Service Exposure Strategy

**Decision**: Use NodePort for frontend, ClusterIP for backend; `minikube service` for access.

**Rationale**:
- NodePort works reliably on all platforms
- `minikube service` handles IP/port discovery
- No need for LoadBalancer (requires tunnel)
- Per spec: FR-018, FR-019, FR-020

**Access Methods**:
| Method | Use Case | Command |
|--------|----------|---------|
| minikube service | Primary (opens browser) | `minikube service todo-frontend -n todo-app` |
| port-forward | Alternative (any service type) | `kubectl port-forward svc/todo-frontend 3000:3000` |
| minikube tunnel | LoadBalancer services | `minikube tunnel` (requires sudo) |

**Alternatives Considered**:
- Ingress only: Rejected - adds complexity for local demo
- LoadBalancer with tunnel: Rejected - requires sudo, more setup

---

### R7: Docker Environment Integration

**Decision**: Use `eval $(minikube docker-env)` in each terminal session.

**Rationale**:
- Enables building images directly in Minikube's Docker
- Avoids need for registry or `minikube image load`
- Session-specific (doesn't affect host Docker permanently)
- Per Constitution: Local images without external registry

**Workflow**:
```bash
# Configure current terminal
eval $(minikube docker-env)

# Build images (go to backend/frontend dirs)
docker build -t todo-backend:local ./backend
docker build -t todo-frontend:local ./frontend

# Images now available in Minikube without push
```

**Alternatives Considered**:
- `minikube image load`: Rejected - slower, requires pre-built image
- Local registry: Rejected - adds infrastructure complexity
- Remote registry: Rejected - requires internet, slower deploys

---

### R8: Verification Checklist Design

**Decision**: 10-item shell script for pre-deployment verification.

**Rationale**:
- Ensures cluster is healthy before deployment
- Catches common issues early
- Per spec: FR-014 (verification checklist documented)
- Scriptable for automation

**Checklist Items**:
1. minikube status
2. kubectl get nodes (Ready)
3. System pods running
4. Ingress addon enabled
5. Metrics-server enabled
6. kubectl top works
7. Docker env configured
8. kubectl context correct
9. Cluster info accessible
10. Test pod creation succeeds

**Alternatives Considered**:
- Manual commands only: Rejected - error-prone
- Separate verification tool: Rejected - overkill for local setup

---

## Technology Decisions Summary

| Decision | Choice | Confidence |
|----------|--------|------------|
| Driver | docker | High |
| Memory | 4096MB default | High |
| CPUs | 2 default | High |
| K8s version | stable | High |
| Addons | ingress, metrics-server | High |
| Service access | minikube service | High |
| Docker integration | minikube docker-env | High |
| Verification | 10-item checklist | High |

## Open Questions (None)

All research questions resolved. Ready for implementation.
