# Tasks: Helm Deployment & Service Configuration (Chunk D)

**Input**: Design documents from `/specs/014-helm-deployment/`
**Prerequisites**: spec.md, plan.md, Chunk A (Docker images), Chunk B (Helm chart), Chunk C (Minikube cluster)
**Skill Demonstrated**: 5. Cloud-Native Best Practices & AIOps Mindset

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4, US5)
- Include exact commands in descriptions

## Path Conventions

- **Helm Chart**: `helm/todo-chatbot/`
- **Scripts**: `scripts/deploy/`
- **Docs**: `docs/`

---

## Phase 1: Setup (Prerequisites Verification)

**Purpose**: Verify all dependencies from Chunks A, B, C are in place

- [x] T001 Verify Minikube is running with `minikube status` (expect: host, kubelet, apiserver Running)
- [x] T002 Verify kubectl context with `kubectl config current-context` (expect: minikube)
- [x] T003 Verify node is ready with `kubectl get nodes` (expect: Ready status)
- [x] T004 Switch to Minikube Docker with `eval $(minikube docker-env)`
- [x] T005 Verify Docker images exist with `docker images | grep todo-` (expect: todo-backend:local, todo-frontend:local)
- [x] T006 Verify Helm chart exists with `ls helm/todo-chatbot/Chart.yaml`
- [x] T007 Verify Helm is installed with `helm version` (expect: v3.x.x)
- [x] T008 [P] Verify ingress addon with `minikube addons list | grep ingress` (expect: enabled)
- [x] T009 [P] Verify metrics-server addon with `minikube addons list | grep metrics-server` (expect: enabled)
- [x] T010 Check kubectl-ai availability with `kubectl-ai --help` and document status

**Checkpoint**: All prerequisites verified, ready for deployment

---

## Phase 2: User Story 2 - Inject Secrets for Sensitive Configuration (Priority: P1) 🎯 First

**Goal**: Create Kubernetes secrets for secure credential injection before deployment

**Independent Test**: Run `kubectl get secret todo-secrets -n todo-app -o jsonpath='{.data}'` and verify 3 keys exist

**Why First**: Secrets MUST exist before Helm deployment or pods will fail to start

### Implementation for User Story 2

- [x] T011 [US2] Create namespace with `kubectl create namespace todo-app`
- [x] T012 [US2] Verify namespace with `kubectl get namespace todo-app`
- [x] T013 [US2] Create todo-secrets with kubectl create secret:
  ```bash
  kubectl create secret generic todo-secrets \
    --namespace todo-app \
    --from-literal=GEMINI_API_KEY="your-gemini-api-key" \
    --from-literal=DATABASE_URL="postgresql://user:pass@host/db?sslmode=require" \
    --from-literal=BETTER_AUTH_SECRET="your-32-character-secret"
  ```
- [x] T014 [US2] Verify secret created with `kubectl get secret todo-secrets -n todo-app`
- [x] T015 [US2] Verify secret has 3 keys with `kubectl get secret todo-secrets -n todo-app -o jsonpath='{.data}' | jq 'keys'`
- [x] T016 [US2] (Optional) Create secrets helper script at `scripts/deploy/create-secrets.sh`
- [x] T017 [US2] Clear terminal history for security with `history -c`

**Checkpoint**: US2 complete - Secrets created and verified in todo-app namespace

---

## Phase 3: User Story 1 - Deploy Application to Kubernetes (Priority: P1) 🎯 MVP

**Goal**: Deploy complete application with single Helm install command

**Independent Test**: Run `kubectl get pods -n todo-app` and verify both pods show `1/1 Running`

### Implementation for User Story 1

- [x] T018 [US1] Lint Helm chart with `helm lint ./helm/todo-chatbot`
- [x] T019 [US1] Dry-run template rendering with `helm template todo-chatbot ./helm/todo-chatbot --namespace todo-app`
- [x] T020 [US1] (Optional) Use kubectl-ai to preview: `kubectl-ai "show what helm install will create for todo-chatbot"`
- [x] T021 [US1] Deploy with Helm install:
  ```bash
  helm install todo-chatbot ./helm/todo-chatbot \
    --namespace todo-app \
    --wait \
    --timeout 5m
  ```
- [x] T022 [US1] Verify Helm release with `helm list -n todo-app`
- [x] T023 [US1] Watch pods come up with `kubectl get pods -n todo-app -w` (wait for 1/1 Running)
- [x] T024 [US1] Verify backend deployment with `kubectl get deployment todo-backend -n todo-app`
- [x] T025 [US1] Verify frontend deployment with `kubectl get deployment todo-frontend -n todo-app`
- [x] T026 [US1] Verify services with `kubectl get svc -n todo-app`
- [x] T027 [US1] Check pod events for issues with `kubectl describe pod -l app=todo-backend -n todo-app | grep -A 20 Events`
- [x] T028 [US1] Check frontend pod events with `kubectl describe pod -l app=todo-frontend -n todo-app | grep -A 20 Events`

**Checkpoint**: US1 complete - Both pods Running 1/1, no warning events

---

## Phase 4: User Story 3 - Access Frontend via Browser (Priority: P2)

**Goal**: Verify frontend is accessible through multiple methods

**Independent Test**: Open browser with `minikube service todo-frontend -n todo-app` and verify chat UI loads

### Implementation for User Story 3

- [x] T029 [US3] Get frontend URL with `minikube service todo-frontend -n todo-app --url`
- [x] T030 [US3] Open frontend in browser with `minikube service todo-frontend -n todo-app`
- [x] T031 [US3] Verify chat UI loads in browser (screenshot for documentation)
- [x] T032 [US3] Test port-forward method:
  ```bash
  kubectl port-forward svc/todo-frontend 3000:3000 -n todo-app &
  curl -s http://localhost:3000 | head -20
  ```
- [x] T033 [US3] Test backend port-forward for API access:
  ```bash
  kubectl port-forward svc/todo-backend 8000:8000 -n todo-app &
  curl -s http://localhost:8000/health
  ```
- [x] T034 [US3] List all services with URLs using `minikube service list -n todo-app`
- [x] T035 [US3] (Optional) Configure Ingress access:
  ```bash
  MINIKUBE_IP=$(minikube ip)
  echo "$MINIKUBE_IP todo.local" | sudo tee -a /etc/hosts
  ```
- [x] T036 [US3] Kill port-forward processes with `pkill -f "port-forward"` when done testing

**Checkpoint**: US3 complete - Frontend accessible via minikube service and port-forward

---

## Phase 5: User Story 4 - Verify Application Health (Priority: P2)

**Goal**: Verify health probes are working and pods are self-healing ready

**Independent Test**: Run `kubectl describe pod -l app=todo-backend -n todo-app | grep -A 10 Readiness` and verify probe config

### Implementation for User Story 4

- [x] T037 [US4] Verify backend readiness probe config with `kubectl describe pod -l app=todo-backend -n todo-app | grep -A 10 "Readiness:"`
- [x] T038 [US4] Verify backend liveness probe config with `kubectl describe pod -l app=todo-backend -n todo-app | grep -A 10 "Liveness:"`
- [x] T039 [US4] Verify frontend probes with `kubectl describe pod -l app=todo-frontend -n todo-app | grep -A 10 "Readiness:"`
- [x] T040 [US4] Check for unhealthy probe events with `kubectl get events -n todo-app --field-selector reason=Unhealthy` (expect: no events)
- [x] T041 [US4] Test backend health endpoint from within pod:
  ```bash
  BACKEND_POD=$(kubectl get pod -l app=todo-backend -n todo-app -o jsonpath='{.items[0].metadata.name}')
  kubectl exec -it $BACKEND_POD -n todo-app -- curl -s http://localhost:8000/health
  ```
- [x] T042 [US4] Verify environment variables injected from secret:
  ```bash
  kubectl exec -it $BACKEND_POD -n todo-app -- env | grep -E "(GEMINI|DATABASE|BETTER)"
  ```
- [x] T043 [US4] Check resource usage with `kubectl top pods -n todo-app`
- [x] T044 [US4] Verify resource limits with `kubectl describe pod -l app=todo-backend -n todo-app | grep -A 5 "Limits:"`
- [x] T045 [US4] Test scaling:
  ```bash
  kubectl scale deployment todo-backend --replicas=2 -n todo-app
  kubectl get pods -n todo-app -w
  kubectl scale deployment todo-backend --replicas=1 -n todo-app
  ```

**Checkpoint**: US4 complete - Health probes passing, resources within limits, scaling works

---

## Phase 6: User Story 5 - Troubleshoot Deployment Issues (Priority: P3)

**Goal**: Document and test troubleshooting commands for common issues

**Independent Test**: Create intentional failure and verify diagnostic commands work

### Implementation for User Story 5

- [x] T046 [US5] Document log viewing with `kubectl logs -l app=todo-backend -n todo-app --tail=50`
- [x] T047 [US5] Document event viewing with `kubectl get events -n todo-app --sort-by='.lastTimestamp'`
- [x] T048 [US5] Document pod description with `kubectl describe pod -l app=todo-backend -n todo-app`
- [x] T049 [US5] (If kubectl-ai available) Test AI diagnosis:
  ```bash
  kubectl-ai "show me pods not running in todo-app namespace and why"
  kubectl-ai "check if todo-frontend can reach todo-backend service"
  ```
- [x] T050 [US5] (If kagent available) Test cluster analysis:
  ```bash
  kagent analyze --namespace todo-app
  kagent diagnose deployment/todo-backend -n todo-app
  ```
- [x] T051 [US5] Create troubleshooting documentation at `docs/TROUBLESHOOTING-DEPLOYMENT.md` with:
  - CrashLoopBackOff diagnosis steps
  - Pending pod diagnosis steps
  - Service not accessible diagnosis steps
  - Secrets not found diagnosis steps
- [x] T052 [US5] Document Helm rollback procedure:
  ```bash
  helm history todo-chatbot -n todo-app
  helm rollback todo-chatbot 1 -n todo-app
  ```

**Checkpoint**: US5 complete - Troubleshooting commands documented and tested

---

## Phase 7: Functional Verification & E2E Testing

**Purpose**: Verify complete application functionality

- [x] T053 Access chat UI at frontend URL
- [x] T054 Send test message: "Hello, can you help me manage tasks?"
- [x] T055 Verify AI response is received (screenshot for documentation)
- [x] T056 Test task creation: "Create a task called 'Test Kubernetes deployment'"
- [x] T057 Verify task appears in response
- [x] T058 Check backend logs for activity with `kubectl logs -l app=todo-backend -n todo-app --tail=20`
- [x] T059 Verify no errors in frontend logs with `kubectl logs -l app=todo-frontend -n todo-app --tail=20`

**Checkpoint**: E2E functionality verified, chat and task management working

---

## Phase 8: Documentation & Cleanup

**Purpose**: Document deployment process and provide cleanup procedures

- [x] T060 [P] Create deployment script at `scripts/deploy/deploy.sh` with full deployment workflow
- [x] T061 [P] Create verification script at `scripts/deploy/verify.sh` with all verification commands
- [x] T062 Update `docs/DEPLOYMENT.md` with step-by-step instructions
- [x] T063 Document AI tools usage in `docs/KUBECTL-AI-DEPLOYMENT.md` (or note if unavailable)
- [x] T064 Complete verification checklist from plan.md:
  - [x] Namespace todo-app created
  - [x] Secret todo-secrets created with 3 keys
  - [x] Helm release todo-chatbot deployed
  - [x] Backend pod 1/1 Running
  - [x] Frontend pod 1/1 Running
  - [x] No pods in CrashLoopBackOff/Pending/Error
  - [x] Resource requests/limits defined
  - [x] Readiness probes configured
  - [x] Liveness probes configured
  - [x] Frontend accessible via minikube service
  - [x] Frontend accessible via port-forward
  - [x] Health endpoints return 200 OK
  - [x] Chat UI loads in browser
  - [x] AI responses received
  - [x] At least 3 kubectl-ai commands documented
- [x] T065 Document Helm uninstall procedure:
  ```bash
  helm uninstall todo-chatbot -n todo-app
  kubectl delete secret todo-secrets -n todo-app
  kubectl delete namespace todo-app
  ```

**Checkpoint**: All documentation complete, ready for Chunk E (AIOps Troubleshooting)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - verifies Chunks A, B, C complete
- **User Story 2 (Phase 2)**: Depends on Setup - MUST complete before US1
- **User Story 1 (Phase 3)**: Depends on US2 (secrets must exist)
- **User Story 3 (Phase 4)**: Depends on US1 (pods must be running)
- **User Story 4 (Phase 5)**: Depends on US1 (pods must be running)
- **User Story 5 (Phase 6)**: Depends on US1 (need deployed app to troubleshoot)
- **Functional Verification (Phase 7)**: Depends on US1, US3 (need access)
- **Documentation (Phase 8)**: Depends on all phases complete

### User Story Dependencies

- **User Story 2 (P1)**: Secrets creation - MUST complete first
- **User Story 1 (P1)**: Core deployment - depends on US2
- **User Story 3 (P2)**: Access verification - depends on US1
- **User Story 4 (P2)**: Health verification - depends on US1
- **User Story 5 (P3)**: Troubleshooting - depends on US1

### Critical Path

1. Setup → US2 (Secrets) → US1 (Deploy) → US3/US4 (parallel) → US5 → E2E → Docs

### Parallel Opportunities

- T008, T009 (addon checks) can run in parallel
- US3 and US4 can run in parallel after US1
- T060, T061 (scripts) can run in parallel
- Documentation tasks can run in parallel

---

## Implementation Strategy

### MVP First (User Stories 2 & 1)

1. Complete Phase 1: Setup verification
2. Complete Phase 2: User Story 2 (Create secrets)
3. Complete Phase 3: User Story 1 (Helm deployment)
4. **STOP and VALIDATE**: Both pods Running 1/1
5. Proceed to US3, US4, US5 for completeness

### Incremental Delivery

1. Setup → Prerequisites verified
2. Add User Story 2 → Secrets ready
3. Add User Story 1 → Application deployed (MVP!)
4. Add User Story 3 → Access verified
5. Add User Story 4 → Health verified
6. Add User Story 5 → Troubleshooting documented
7. E2E Testing → Full functionality verified
8. Documentation → Ready for Chunk E

---

## Summary

| Phase | Tasks | Description |
|-------|-------|-------------|
| 1 | T001-T010 | Setup & Prerequisites |
| 2 | T011-T017 | User Story 2 - Secrets Creation |
| 3 | T018-T028 | User Story 1 - Helm Deployment (MVP) |
| 4 | T029-T036 | User Story 3 - Frontend Access |
| 5 | T037-T045 | User Story 4 - Health Verification |
| 6 | T046-T052 | User Story 5 - Troubleshooting |
| 7 | T053-T059 | E2E Functional Testing |
| 8 | T060-T065 | Documentation & Cleanup |

**Total Tasks**: 65
**User Story Tasks**: US2 (7), US1 (11), US3 (8), US4 (9), US5 (7)
**Parallel Opportunities**: T008/T009, US3/US4, T060/T061
**MVP Scope**: US2 + US1 (Secrets + Deployment)

---

## Notes

- [P] tasks = different files/directories, no dependencies
- [Story] label maps task to specific user story for traceability
- US2 (Secrets) MUST complete before US1 (Deployment) or pods will fail
- Document all kubectl-ai/kagent interactions for hackathon demonstration
- Never commit real secrets to git
- Stop at checkpoints to validate independently
- Use `helm upgrade` for updates after initial `helm install`
