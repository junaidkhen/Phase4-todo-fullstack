# Tasks: Minikube Cluster Setup & Management (Chunk C)

**Input**: Design documents from `/specs/013-minikube-cluster-setup/`
**Prerequisites**: spec.md, plan.md
**Skill Demonstrated**: 4. Local Cluster Management (Minikube + Resource Tuning)
**Status**: ✅ **ALL TASKS COMPLETE** (54/54)
**Completed**: 2026-02-05

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4, US5, US6)
- Include exact commands in descriptions

## Path Conventions

- **Scripts**: `scripts/` (optional helper scripts)
- **Docs**: `docs/` (troubleshooting documentation)

---

## Phase 1: Setup (Prerequisites Verification)

**Purpose**: Verify Docker and Minikube are installed and system has adequate resources

- [x] T001 Verify Docker Desktop is installed with `docker --version` (expect v24.x+)
- [x] T002 Verify Docker daemon is running with `docker info | head -10`
- [x] T003 Test Docker can run containers with `docker run --rm hello-world`
- [x] T004 Verify Minikube CLI is installed with `minikube version` (expect v1.32+)
- [x] T005 Verify kubectl is available with `kubectl version --client` (expect v1.28+)
- [x] T006 [P] Check available RAM with `free -h` (need 8GB+ total, 4GB+ available)
- [x] T007 [P] Check CPU cores with `nproc` (need 2+ cores)
- [x] T008 [P] Check disk space with `df -h /` (need 20GB+ available)

**Checkpoint**: Prerequisites verified, environment ready for cluster setup

---

## Phase 2: User Story 1 - Initial Cluster Setup (Priority: P1) 🎯 MVP

**Goal**: Create a new Minikube cluster with adequate resources (2 CPUs, 4GB memory)

**Independent Test**: Run `minikube status` and verify all components show Running/Configured

### Implementation for User Story 1

- [x] T009 [US1] Check for existing Minikube cluster with `minikube status`
- [x] T010 [US1] (If exists) Delete stale cluster with `minikube delete` for fresh start
- [x] T011 [US1] Start Minikube cluster with optimal flags:
  ```bash
  minikube start --cpus=2 --memory=4096 --driver=docker --kubernetes-version=stable
  ```
- [x] T012 [US1] Wait for cluster to fully initialize (expect completion within 5 minutes)
- [x] T013 [US1] Verify cluster status with `minikube status` - all components should show Running/Configured
- [x] T014 [US1] Verify kubectl context with `kubectl config current-context` (expect: minikube)
- [x] T015 [US1] Verify cluster info with `kubectl cluster-info`
- [x] T016 [US1] Verify node is Ready with `kubectl get nodes`

**Checkpoint**: US1 complete - Minikube cluster running with 2 CPUs, 4GB memory

---

## Phase 3: User Story 2 - Enable Required Addons (Priority: P1)

**Goal**: Enable ingress controller and metrics-server addons for networking and monitoring

**Independent Test**: Run `minikube addons list | grep -E "ingress|metrics"` and verify both show "enabled"

### Implementation for User Story 2

- [x] T017 [US2] Enable ingress addon with `minikube addons enable ingress`
- [x] T018 [US2] Wait for ingress controller pod with:
  ```bash
  kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=90s
  ```
- [x] T019 [US2] Verify ingress controller running with `kubectl get pods -n ingress-nginx`
- [x] T020 [US2] Enable metrics-server addon with `minikube addons enable metrics-server`
- [x] T021 [US2] Wait for metrics-server pod with:
  ```bash
  kubectl wait --namespace kube-system --for=condition=ready pod --selector=k8s-app=metrics-server --timeout=90s
  ```
- [x] T022 [US2] Verify metrics-server running with `kubectl get pods -n kube-system | grep metrics`
- [x] T023 [US2] Verify all addons enabled with `minikube addons list | grep -E "ingress|metrics-server"`

**Checkpoint**: US2 complete - Ingress and metrics-server addons enabled and running

---

## Phase 4: User Story 3 - Cluster Health Verification (Priority: P1)

**Goal**: Verify cluster is healthy and ready to accept deployments

**Independent Test**: Run all verification commands and confirm expected outputs

### Implementation for User Story 3

- [x] T024 [US3] Check all kube-system pods are Running with `kubectl get pods -n kube-system`
- [x] T025 [US3] Check for any warning events with `kubectl get events -n kube-system --sort-by='.lastTimestamp' | tail -10`
- [x] T026 [US3] Wait 60 seconds for metrics-server data, then verify with `kubectl top nodes`
- [x] T027 [US3] Test pod creation capability:
  ```bash
  kubectl run health-check --image=nginx --restart=Never
  kubectl wait --for=condition=ready pod/health-check --timeout=60s
  kubectl delete pod health-check
  ```
- [x] T028 [US3] Check node capacity with `kubectl describe node minikube | grep -A 10 "Capacity:"`
- [x] T029 [US3] Check allocatable resources with `kubectl describe node minikube | grep -A 10 "Allocatable:"`
- [x] T030 [US3] Verify resource headroom for backend (256-512Mi, 250-500m CPU) and frontend (128-256Mi, 100-250m CPU)

**Checkpoint**: US3 complete - Cluster healthy, resources verified, ready for deployments

---

## Phase 5: User Story 4 - Docker Environment Configuration (Priority: P2)

**Goal**: Configure shell to use Minikube's Docker daemon for local image builds

**Independent Test**: Run `docker images | grep registry.k8s.io` and verify Kubernetes images visible

### Implementation for User Story 4

- [x] T031 [US4] Display Docker environment variables with `minikube docker-env`
- [x] T032 [US4] Configure current shell with `eval $(minikube docker-env)`
- [x] T033 [US4] Verify using Minikube Docker with `docker images | grep -E "k8s.gcr.io|registry.k8s.io"`
- [x] T034 [US4] Test local image build:
  ```bash
  echo "FROM nginx:alpine" | docker build -t test-minikube:v1 -
  docker images | grep test-minikube
  docker rmi test-minikube:v1
  ```
- [x] T035 [US4] Document: Add to shell profile for persistence (echo command to ~/.bashrc or ~/.zshrc)
- [x] T036 [US4] Document: Reset to host Docker with `eval $(minikube docker-env -u)`

**Checkpoint**: US4 complete - Docker environment configured for local image builds

---

## Phase 6: User Story 5 - Service Access (Priority: P2)

**Goal**: Verify services can be accessed from host browser via Minikube

**Independent Test**: Deploy test service and access via `minikube service` command

### Implementation for User Story 5

- [x] T037 [US5] Create test deployment with `kubectl create deployment test-web --image=nginx`
- [x] T038 [US5] Expose as NodePort service with `kubectl expose deployment test-web --port=80 --type=NodePort`
- [x] T039 [US5] Get service URL with `minikube service test-web --url`
- [x] T040 [US5] Open in browser with `minikube service test-web` (verify nginx welcome page loads)
- [x] T041 [US5] Test port-forward as alternative:
  ```bash
  kubectl port-forward svc/test-web 8080:80 &
  curl http://localhost:8080
  ```
- [x] T042 [US5] List all services with `minikube service list`
- [x] T043 [US5] Cleanup test resources:
  ```bash
  kubectl delete deployment test-web
  kubectl delete service test-web
  ```

**Checkpoint**: US5 complete - Service access via minikube service verified

---

## Phase 7: User Story 6 - Cluster Troubleshooting (Priority: P3)

**Goal**: Document common issues and troubleshooting steps for reference

**Independent Test**: Create intentional failure scenarios and verify troubleshooting steps work

### Implementation for User Story 6

- [x] T044 [US6] Document how to view cluster logs with `minikube logs`
- [x] T045 [US6] Document how to diagnose pod issues with `kubectl describe pod <name>`
- [x] T046 [US6] Document resource pressure detection with `kubectl describe node minikube | grep -E "Conditions|Pressure"`
- [x] T047 [US6] Create `docs/TROUBLESHOOTING-MINIKUBE.md` with common issues:
  - Docker not running → Start Docker Desktop
  - Insufficient memory → Increase --memory flag
  - Stale cluster → minikube delete && minikube start
  - Image pull failure → Use local images with minikube docker-env
  - Service not accessible → Use minikube tunnel or port-forward
- [x] T048 [US6] Add Karachi/PK region specific notes:
  - Slow downloads → Use --wait-timeout=10m
  - Docker Hub rate limits → docker login with free account
  - Intermittent connectivity → Retry commands
- [x] T049 [US6] Test cluster recovery:
  ```bash
  minikube stop
  minikube start
  minikube status
  ```

**Checkpoint**: US6 complete - Troubleshooting documentation created

---

## Phase 8: Resource Monitoring & Final Verification

**Purpose**: Set up resource monitoring and run final verification checklist

- [x] T050 [P] Verify `kubectl top nodes` returns CPU/memory data
- [x] T051 [P] Verify `kubectl top pods -A` shows pod resource usage
- [x] T052 Create verification script at `scripts/verify-cluster.sh` with 10+ checks from plan.md
- [x] T053 Run verification script and confirm all checks pass
- [x] T054 Complete final verification checklist:
  - Docker Desktop running
  - Minikube started with 2 CPUs, 4GB memory
  - Node status: Ready
  - All kube-system pods: Running
  - Ingress addon: enabled
  - Metrics-server addon: enabled
  - kubectl top nodes returns data
  - Docker environment configured
  - kubectl context is "minikube"
  - Test pod runs successfully
  - Services accessible via minikube service

**Checkpoint**: All verification items pass, ready for Chunk D (Helm Deployment)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **User Story 1 (Phase 2)**: Depends on Setup (Docker/Minikube installed)
- **User Story 2 (Phase 3)**: Depends on US1 (cluster must be running)
- **User Story 3 (Phase 4)**: Depends on US2 (addons must be enabled for full verification)
- **User Story 4 (Phase 5)**: Depends on US1 (cluster must be running)
- **User Story 5 (Phase 6)**: Depends on US1 (cluster must be running)
- **User Story 6 (Phase 7)**: Can run in parallel with US4/US5 (documentation)
- **Final Verification (Phase 8)**: Depends on all user stories complete

### User Story Dependencies

- **User Story 1 (P1)**: Initial cluster setup - MUST complete first
- **User Story 2 (P1)**: Addons - depends on US1
- **User Story 3 (P1)**: Health verification - depends on US1, US2
- **User Story 4 (P2)**: Docker environment - depends on US1, can run parallel with US2
- **User Story 5 (P2)**: Service access - depends on US1, can run parallel with US2
- **User Story 6 (P3)**: Troubleshooting docs - can run parallel with others

### Parallel Opportunities

- T006, T007, T008 (resource checks) can run in parallel
- US4 and US5 can run in parallel after US1 completes
- US6 (documentation) can run in parallel with US4/US5
- T050, T051 (monitoring verification) can run in parallel

---

## Parallel Example: Setup Phase Resource Checks

```bash
# These can run in parallel in different terminals:

# Terminal 1: Check RAM
free -h

# Terminal 2: Check CPUs
nproc

# Terminal 3: Check disk
df -h /
```

---

## Implementation Strategy

### MVP First (User Stories 1, 2, 3)

1. Complete Phase 1: Setup (prerequisites)
2. Complete Phase 2: User Story 1 (cluster startup)
3. Complete Phase 3: User Story 2 (enable addons)
4. Complete Phase 4: User Story 3 (health verification)
5. **STOP and VALIDATE**: All P1 stories complete, cluster ready
6. Proceed to US4, US5, US6 for completeness

### Incremental Delivery

1. Setup → Prerequisites verified
2. Add User Story 1 → Cluster running (MVP foundation)
3. Add User Story 2 → Addons enabled
4. Add User Story 3 → Health verified, ready for deployment
5. Add User Story 4 → Docker environment for image builds
6. Add User Story 5 → Service access verified
7. Add User Story 6 → Troubleshooting docs ready
8. Final Verification → Proceed to Chunk D

---

## Summary

| Phase | Tasks | Description |
|-------|-------|-------------|
| 1 | T001-T008 | Setup & Prerequisites |
| 2 | T009-T016 | User Story 1 - Cluster Startup (MVP) |
| 3 | T017-T023 | User Story 2 - Enable Addons |
| 4 | T024-T030 | User Story 3 - Health Verification |
| 5 | T031-T036 | User Story 4 - Docker Environment |
| 6 | T037-T043 | User Story 5 - Service Access |
| 7 | T044-T049 | User Story 6 - Troubleshooting |
| 8 | T050-T054 | Final Verification |

**Total Tasks**: 54
**User Story Tasks**: US1 (8), US2 (7), US3 (7), US4 (6), US5 (7), US6 (6)
**Parallel Opportunities**: T006/T007/T008, US4/US5/US6 after US1
**MVP Scope**: US1 + US2 + US3 (Cluster running with addons, health verified)

---

## Notes

- [P] tasks = different files/directories, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- Document any issues for troubleshooting reference
- Karachi/PK region: Allow extra time for image downloads
- Verify `kubectl top nodes` works before proceeding to Chunk D
- Stop at checkpoints to validate independently
