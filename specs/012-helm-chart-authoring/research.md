# Research: Helm Chart Authoring (Chunk B)

**Date**: 2026-01-31
**Spec**: [spec.md](./spec.md)
**Plan**: [plan.md](./plan.md)

## Research Questions Resolved

### R1: Helm Chart Structure Best Practices

**Decision**: Use standard Helm 3 structure with _helpers.tpl for DRY templates.

**Rationale**:
- Standard structure ensures compatibility with Helm ecosystem
- _helpers.tpl reduces duplication in labels and names
- NOTES.txt provides user-friendly post-install guidance
- .helmignore keeps chart packages small

**Alternatives Considered**:
- Kustomize: Rejected - Helm provides better parameterization for this use case
- Raw YAML with kubectl: Rejected - no templating, versioning, or upgrade support
- Umbrella chart with subcharts: Rejected - overkill for 2 services

---

### R2: Secret Management Pattern

**Decision**: Use Kubernetes Secret resource with values from Helm values.yaml, base64-encoded in template.

**Rationale**:
- Helm's `b64enc` function handles encoding automatically
- Values can be overridden via -f or --set without changing chart
- Secrets stored in cluster (not in image or configmap)
- Per Phase IV Constitution Principle IV: Security Through Secrets

**Alternatives Considered**:
- External Secrets Operator: Rejected - adds dependency for local dev
- Sealed Secrets: Rejected - overkill for Minikube demo
- Environment variables in deployment: Rejected - exposes values in spec

---

### R3: Service Exposure Strategy

**Decision**: Backend uses ClusterIP (internal), Frontend uses NodePort (external for Minikube).

**Rationale**:
- ClusterIP keeps backend secure (only accessible within cluster)
- NodePort works reliably with Minikube without additional setup
- Per spec: FR-009 (ClusterIP) and FR-010 (NodePort)
- `minikube service` works seamlessly with NodePort

**Alternatives Considered**:
- Both LoadBalancer: Rejected - requires minikube tunnel, more complex
- Both ClusterIP + Ingress: Rejected - needs ingress controller setup
- Port-forward only: Rejected - less production-like

---

### R4: Probe Configuration Defaults

**Decision**: Use HTTP probes with path-based checks, configurable delays.

**Rationale**:
- HTTP probes are more reliable than TCP for web applications
- `/health` endpoint exists in backend (FastAPI standard)
- `/` works for frontend (Next.js serves index)
- Configurable via values.yaml for tuning

**Defaults Chosen**:
| Probe | initialDelaySeconds | periodSeconds | failureThreshold |
|-------|--------------------:|---------------:|-----------------:|
| Readiness | 10 | 5 | 3 |
| Liveness | 15 | 10 | 3 |

**Alternatives Considered**:
- TCP probes: Rejected - doesn't verify application health
- Exec probes: Rejected - adds complexity, requires curl in image
- No probes: Rejected - violates Constitution Principle VI

---

### R5: Resource Defaults for Minikube

**Decision**: Conservative defaults that fit in 4GB Minikube.

**Rationale**:
- Per Constitution Principle V: Resource-Efficient Local Deployment
- Backend needs more memory (Gemini SDK, database connections)
- Frontend is lighter (static serving)
- Requests ensure scheduling, limits prevent runaway

**Defaults Chosen**:
| Service | CPU Request | CPU Limit | Memory Request | Memory Limit |
|---------|------------:|----------:|---------------:|-------------:|
| Backend | 250m | 500m | 256Mi | 512Mi |
| Frontend | 100m | 250m | 128Mi | 256Mi |
| **Total** | 350m | 750m | 384Mi | 768Mi |

**Alternatives Considered**:
- No limits: Rejected - risks OOM for entire cluster
- Higher limits: Rejected - may not fit in 4GB Minikube
- Auto-scaling: Rejected - out of scope per spec

---

### R6: Template Function Strategy

**Decision**: Use _helpers.tpl with 7 named templates for consistency.

**Templates Defined**:
1. `todo-chatbot.name` - Base chart name
2. `todo-chatbot.fullname` - Full name with release
3. `todo-chatbot.chart` - Chart name and version
4. `todo-chatbot.labels` - Common metadata labels
5. `todo-chatbot.backendSelectorLabels` - Backend pod selectors
6. `todo-chatbot.frontendSelectorLabels` - Frontend pod selectors
7. `todo-chatbot.secretName` - Consistent secret naming
8. `todo-chatbot.configMapName` - Consistent configmap naming

**Rationale**:
- Reduces duplication across 8 template files
- Ensures consistent naming and labeling
- Standard Helm practice

**Alternatives Considered**:
- Inline labels everywhere: Rejected - error-prone, harder to maintain
- Helm built-ins only: Rejected - less control over naming

---

### R7: kubectl-ai Integration

**Decision**: Document kubectl-ai usage examples but provide manual fallbacks.

**Rationale**:
- Per Constitution Principle II: AI-Assisted DevOps First
- kubectl-ai may not be available on all systems
- Provides learning opportunity when available
- Manual templates ensure completion regardless

**Alternatives Considered**:
- Require kubectl-ai: Rejected - blocks users without it
- Skip kubectl-ai: Rejected - misses AIOps demonstration

---

## Technology Decisions Summary

| Decision | Choice | Confidence |
|----------|--------|------------|
| Chart type | application | High |
| Template helpers | _helpers.tpl | High |
| Secret management | Helm-managed Secret | High |
| Backend service | ClusterIP | High |
| Frontend service | NodePort (30080) | High |
| Probe type | HTTP GET | High |
| Resource strategy | Requests + Limits | High |
| AI assistance | kubectl-ai with fallback | Medium |

## Open Questions (None)

All research questions resolved. Ready for implementation.
