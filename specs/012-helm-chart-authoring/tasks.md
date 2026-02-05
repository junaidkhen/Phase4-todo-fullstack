# Tasks: Helm Chart Authoring (Chunk B)

**Input**: Design documents from `/specs/012-helm-chart-authoring/`
**Prerequisites**: spec.md, plan.md
**Skill Demonstrated**: 2. Helm Chart Authoring & Templating (with kubectl-ai help)
**Status**: ✅ **ALL TASKS COMPLETE** (49/49)
**Completed**: 2026-02-05

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4, US5)
- Include exact file paths in descriptions

## Path Conventions

- **Helm Chart**: `helm/todo-chatbot/`
- **Templates**: `helm/todo-chatbot/templates/`

---

## Phase 1: Setup (Prerequisites & Verification)

**Purpose**: Verify Helm environment and Docker images from Chunk A

- [x] T001 Verify Helm 3.x is installed with `helm version` ✓ (v3.20.0)
- [x] T002 Verify kubectl context points to Minikube with `kubectl config current-context`
- [x] T003 Verify Minikube is running with `minikube status`
- [x] T004 Switch to Minikube Docker daemon with `eval $(minikube docker-env)` and verify images with `docker images | grep todo-`
- [x] T005 Check if kubectl-ai is available with `kubectl-ai --help` and document availability

**Checkpoint**: Environment ready, images available from Chunk A

---

## Phase 2: Foundational (Chart Structure & Metadata)

**Purpose**: Create base chart structure that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T006 Create chart directory structure: `mkdir -p helm/todo-chatbot/templates`
- [x] T007 Create `helm/todo-chatbot/Chart.yaml` with name=todo-chatbot, version=0.1.0, appVersion=1.0.0
- [x] T008 [P] Create `helm/todo-chatbot/.helmignore` excluding .git, *.md (except README.md), .DS_Store, tests/
- [x] T009 Create `helm/todo-chatbot/templates/_helpers.tpl` with chart name, fullname, labels, backend/frontend selector labels, secret/configmap name helpers
- [x] T010 Run `helm lint helm/todo-chatbot` to verify basic chart structure (expect warnings about missing templates)

**Checkpoint**: Chart structure validated, ready for template creation

---

## Phase 3: User Story 1 - Deploy Application with Helm (Priority: P1) 🎯 MVP

**Goal**: Enable complete application deployment with a single `helm install` command

**Independent Test**: Run `helm lint`, `helm template`, and `helm install --dry-run` to verify all resources render correctly

### Core Configuration for User Story 1

- [x] T011 [US1] Create `helm/todo-chatbot/values.yaml` with all default configuration:
  - namespace: todo-app
  - backend: replicas, image, service (ClusterIP:8000), resources, probes
  - frontend: replicas, image, service (NodePort:3000:30080), resources, probes, env.apiUrl
  - secrets: geminiApiKey, databaseUrl, betterAuthSecret (REPLACE_ME placeholders)
  - config: logLevel

### Namespace & ConfigMap for User Story 1

- [x] T012 [P] [US1] Create `helm/todo-chatbot/templates/namespace.yaml` with namespace from values
- [x] T013 [P] [US1] Create `helm/todo-chatbot/templates/configmap.yaml` with LOG_LEVEL from values.config

### Backend Templates for User Story 1

- [x] T014 [US1] (Optional) Use kubectl-ai to generate backend deployment: `kubectl-ai "create deployment YAML for FastAPI with readiness probe on /health"` and document output
- [x] T015 [US1] Create `helm/todo-chatbot/templates/backend-deployment.yaml` with:
  - Deployment spec with replicas from values.backend.replicas
  - Container image from values.backend.image
  - Port 8000 exposed
  - Environment variables from Secret (GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET)
  - ConfigMap reference for non-sensitive config
  - Readiness probe on /health with values.backend.probes.readiness settings
  - Liveness probe on /health with values.backend.probes.liveness settings
  - Resource requests/limits from values.backend.resources
- [x] T016 [P] [US1] Create `helm/todo-chatbot/templates/backend-service.yaml` with ClusterIP type from values

### Frontend Templates for User Story 1

- [x] T017 [US1] (Optional) Use kubectl-ai to generate frontend deployment: `kubectl-ai "create deployment YAML for Next.js with NodePort service"` and document output
- [x] T018 [US1] Create `helm/todo-chatbot/templates/frontend-deployment.yaml` with:
  - Deployment spec with replicas from values.frontend.replicas
  - Container image from values.frontend.image
  - Port 3000 exposed
  - NEXT_PUBLIC_API_URL from values.frontend.env.apiUrl
  - Readiness probe on / with values.frontend.probes.readiness settings
  - Liveness probe on / with values.frontend.probes.liveness settings
  - Resource requests/limits from values.frontend.resources
- [x] T019 [P] [US1] Create `helm/todo-chatbot/templates/frontend-service.yaml` with NodePort type, nodePort from values

### Validation for User Story 1

- [x] T020 [US1] Run `helm lint helm/todo-chatbot` and verify zero errors
- [x] T021 [US1] Run `helm template todo-chatbot helm/todo-chatbot` and verify 6 resources render (Namespace, ConfigMap, Secret, 2 Deployments, 2 Services)
- [x] T022 [US1] Run `helm template todo-chatbot helm/todo-chatbot > /tmp/rendered.yaml && kubectl apply --dry-run=client -f /tmp/rendered.yaml` to validate syntax

**Checkpoint**: US1 complete - `helm install` can deploy all core resources

---

## Phase 4: User Story 2 - Configure Secrets Securely (Priority: P1)

**Goal**: Manage sensitive credentials through Kubernetes Secrets, never hardcoded

**Independent Test**: Render templates and verify secrets are base64-encoded, deployments reference secretKeyRef

### Implementation for User Story 2

- [x] T023 [US2] Create `helm/todo-chatbot/templates/secret.yaml` with:
  - Secret type: Opaque
  - GEMINI_API_KEY: {{ .Values.secrets.geminiApiKey | b64enc }}
  - DATABASE_URL: {{ .Values.secrets.databaseUrl | b64enc }}
  - BETTER_AUTH_SECRET: {{ .Values.secrets.betterAuthSecret | b64enc }}
- [x] T024 [US2] Verify backend-deployment.yaml references secrets via secretKeyRef (not hardcoded)
- [x] T025 [US2] Run `helm template todo-chatbot helm/todo-chatbot --set secrets.geminiApiKey=test123 | grep -A5 "kind: Secret"` and verify base64 encoding
- [x] T026 [US2] Run `helm install todo-chatbot helm/todo-chatbot --dry-run --set secrets.geminiApiKey=realkey --set secrets.databaseUrl=realdb --set secrets.betterAuthSecret=realsecret` and verify no REPLACE_ME in output

**Checkpoint**: US2 complete - Secrets properly templated and referenced

---

## Phase 5: User Story 3 - Health Monitoring with Probes (Priority: P1)

**Goal**: Configure readiness and liveness probes for self-healing pods

**Independent Test**: Render templates and verify probe configurations match values.yaml

### Implementation for User Story 3

- [x] T027 [US3] Verify backend-deployment.yaml has readinessProbe with:
  - httpGet path: {{ .Values.backend.probes.readiness.path }}
  - port: {{ .Values.backend.probes.readiness.port }}
  - initialDelaySeconds, periodSeconds, failureThreshold from values
- [x] T028 [US3] Verify backend-deployment.yaml has livenessProbe with:
  - httpGet path: {{ .Values.backend.probes.liveness.path }}
  - port: {{ .Values.backend.probes.liveness.port }}
  - initialDelaySeconds, periodSeconds, failureThreshold from values
- [x] T029 [US3] Verify frontend-deployment.yaml has readinessProbe on path / port 3000
- [x] T030 [US3] Verify frontend-deployment.yaml has livenessProbe on path / port 3000
- [x] T031 [US3] Run `helm template todo-chatbot helm/todo-chatbot | grep -A10 "readinessProbe"` and verify probe configuration

**Checkpoint**: US3 complete - All pods have health probes configured

---

## Phase 6: User Story 4 - Resource Management (Priority: P2)

**Goal**: Set resource requests and limits for fair scheduling

**Independent Test**: Render templates and verify resources section appears in all deployments

### Implementation for User Story 4

- [x] T032 [US4] Verify backend-deployment.yaml has resources section with:
  - requests.cpu: {{ .Values.backend.resources.requests.cpu }}
  - requests.memory: {{ .Values.backend.resources.requests.memory }}
  - limits.cpu: {{ .Values.backend.resources.limits.cpu }}
  - limits.memory: {{ .Values.backend.resources.limits.memory }}
- [x] T033 [US4] Verify frontend-deployment.yaml has resources section with frontend resource values
- [x] T034 [US4] Run `helm template todo-chatbot helm/todo-chatbot --set backend.resources.limits.memory=1Gi | grep -A6 "resources"` and verify override works
- [x] T035 [US4] Verify default values in values.yaml: backend (256Mi-512Mi, 250m-500m), frontend (128Mi-256Mi, 100m-250m)

**Checkpoint**: US4 complete - All deployments have resource constraints

---

## Phase 7: User Story 5 - Service Exposure (Priority: P2)

**Goal**: Frontend externally accessible (NodePort), backend internal (ClusterIP)

**Independent Test**: Render templates and verify service types match expected configuration

### Implementation for User Story 5

- [x] T036 [US5] Verify backend-service.yaml has type: {{ .Values.backend.service.type }} (default ClusterIP)
- [x] T037 [US5] Verify frontend-service.yaml has type: {{ .Values.frontend.service.type }} (default NodePort)
- [x] T038 [US5] Verify frontend-service.yaml has conditional nodePort: {{ .Values.frontend.service.nodePort }} when type is NodePort
- [x] T039 [US5] Run `helm template todo-chatbot helm/todo-chatbot | grep -B2 -A5 "kind: Service"` and verify service types
- [x] T040 [US5] Run `helm template todo-chatbot helm/todo-chatbot --set frontend.service.type=LoadBalancer | grep -A5 "todo-frontend"` and verify type override works

**Checkpoint**: US5 complete - Services properly exposed

---

## Phase 8: Documentation & Post-Install

**Purpose**: Chart documentation and user guidance

- [x] T041 [P] Create `helm/todo-chatbot/templates/NOTES.txt` with:
  - Deployed namespace
  - How to access frontend (minikube service command)
  - How to check pod status
  - How to view logs
  - Reminder about secrets
- [x] T042 [P] Create `helm/todo-chatbot/README.md` with:
  - Prerequisites section
  - Installation instructions with secrets file
  - Configuration table (key parameters)
  - Upgrade and uninstall commands
- [x] T043 Document kubectl-ai usage in `docs/KUBECTL-AI-USAGE.md` (or note if unavailable)

**Checkpoint**: Chart fully documented

---

## Phase 9: Final Validation & Testing

**Purpose**: Comprehensive chart validation before deployment

- [x] T044 Run full `helm lint helm/todo-chatbot` and verify zero errors
- [x] T045 Run `helm template todo-chatbot helm/todo-chatbot > /tmp/full-render.yaml` and count resources (expect 7: Namespace, ConfigMap, Secret, 2 Deployments, 2 Services)
- [x] T046 Run `kubectl apply --dry-run=client -f /tmp/full-render.yaml` to validate all Kubernetes syntax
- [x] T047 Run `helm install todo-chatbot helm/todo-chatbot --namespace todo-app --create-namespace --dry-run --set secrets.geminiApiKey=test --set secrets.databaseUrl=test --set secrets.betterAuthSecret=test` and verify success
- [x] T048 Verify no REPLACE_ME or placeholder values appear in dry-run output when secrets are provided
- [x] T049 Complete verification checklist from plan.md:
  - Chart.yaml exists with valid metadata
  - values.yaml has all configurable options
  - .helmignore excludes non-essential files
  - _helpers.tpl has reusable functions
  - All 8 template files exist
  - helm lint passes with zero errors
  - helm template renders all 7 resources
  - kubectl apply --dry-run validates syntax
  - Backend/Frontend deployments have probes
  - Resources are configurable
  - Secrets are injected via secretKeyRef

**Checkpoint**: Chart fully validated, ready for Chunk D (Helm Deployment)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion
- **User Story 1 (Phase 3)**: Depends on Foundational (Phase 2) - CORE MVP
- **User Story 2 (Phase 4)**: Depends on US1 (needs deployment templates)
- **User Story 3 (Phase 5)**: Depends on US1 (needs deployment templates)
- **User Story 4 (Phase 6)**: Depends on US1 (needs deployment templates)
- **User Story 5 (Phase 7)**: Depends on US1 (needs service templates)
- **Documentation (Phase 8)**: Can run in parallel with US2-US5
- **Final Validation (Phase 9)**: Depends on all user stories complete

### User Story Dependencies

- **User Story 1 (P1)**: Core deployment - MUST complete first
- **User Story 2 (P1)**: Secrets - depends on deployment templates from US1
- **User Story 3 (P1)**: Probes - depends on deployment templates from US1
- **User Story 4 (P2)**: Resources - depends on deployment templates from US1
- **User Story 5 (P2)**: Services - depends on service templates from US1

### Within Each User Story

- kubectl-ai query before template creation (optional)
- Create template file
- Verify template renders correctly
- Validate with helm lint/template

### Parallel Opportunities

- T008 (.helmignore) can run parallel with T007 (Chart.yaml)
- T012, T013 (namespace, configmap) can run in parallel
- T016, T019 (services) can run in parallel after deployments
- T041, T042, T043 (documentation) can run in parallel
- US2, US3, US4, US5 can run in parallel after US1 completes

---

## Parallel Example: User Story 1 Services

```bash
# These can run in parallel after deployments are created:

# Terminal 1: Backend Service
# Create helm/todo-chatbot/templates/backend-service.yaml

# Terminal 2: Frontend Service
# Create helm/todo-chatbot/templates/frontend-service.yaml
```

---

## Implementation Strategy

### MVP First (User Story 1)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (chart structure)
3. Complete Phase 3: User Story 1 (core templates)
4. **STOP and VALIDATE**: `helm lint`, `helm template`, `helm install --dry-run`
5. If US1 passes, proceed to US2-US5

### Incremental Delivery

1. Setup + Foundational → Chart structure ready
2. Add User Story 1 → Core deployment works (MVP)
3. Add User Story 2 → Secrets properly managed
4. Add User Story 3 → Health probes configured
5. Add User Story 4 → Resource limits set
6. Add User Story 5 → Service exposure correct
7. Add Documentation → Chart fully documented
8. Final Validation → Ready for Chunk D deployment

---

## Summary

| Phase | Tasks | Description |
|-------|-------|-------------|
| 1 | T001-T005 | Setup & Prerequisites |
| 2 | T006-T010 | Foundational (Chart Structure) |
| 3 | T011-T022 | User Story 1 - Core Deployment (MVP) |
| 4 | T023-T026 | User Story 2 - Secrets Management |
| 5 | T027-T031 | User Story 3 - Health Probes |
| 6 | T032-T035 | User Story 4 - Resource Management |
| 7 | T036-T040 | User Story 5 - Service Exposure |
| 8 | T041-T043 | Documentation |
| 9 | T044-T049 | Final Validation |

**Total Tasks**: 49
**User Story Tasks**: US1 (12), US2 (4), US3 (5), US4 (4), US5 (5)
**Parallel Opportunities**: T008/T007, T012/T013, T016/T019, T041/T042/T043, US2-US5 after US1
**MVP Scope**: US1 (Core Helm deployment with all resources)

---

## Notes

- [P] tasks = different files/directories, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- Document all kubectl-ai interactions for hackathon demonstration
- Never commit real secrets - use values-secrets.yaml (gitignored)
- Verify chart with `helm lint` after each major change
- Stop at checkpoints to validate independently
