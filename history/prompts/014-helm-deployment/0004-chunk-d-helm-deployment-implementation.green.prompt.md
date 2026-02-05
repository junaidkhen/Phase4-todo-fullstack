---
id: 0004
title: Chunk D Helm Deployment Implementation
stage: green
date: 2026-02-01
surface: agent
model: claude-opus-4-5-20251101
feature: 014-helm-deployment
branch: 015-aiops-troubleshooting
user: junaidkh84
command: /sp.implement chunk-d
labels: ["kubernetes", "helm", "deployment", "minikube", "docker", "cloud-native"]
links:
  spec: specs/014-helm-deployment/spec.md
  ticket: null
  adr: null
  pr: null
files:
  - backend/Dockerfile
  - backend/.dockerignore
  - backend/requirements-prod.txt
  - frontend/Dockerfile
  - frontend/.dockerignore
  - frontend/next.config.ts
  - helm/todo-chatbot/Chart.yaml
  - helm/todo-chatbot/values.yaml
  - helm/todo-chatbot/templates/_helpers.tpl
  - helm/todo-chatbot/templates/backend-deployment.yaml
  - helm/todo-chatbot/templates/backend-service.yaml
  - helm/todo-chatbot/templates/frontend-deployment.yaml
  - helm/todo-chatbot/templates/frontend-service.yaml
  - scripts/deploy/create-secrets.sh
  - scripts/deploy/deploy.sh
  - scripts/deploy/verify.sh
  - docs/DEPLOYMENT.md
  - docs/TROUBLESHOOTING-DEPLOYMENT.md
tests:
  - Minikube status verification (PASS)
  - kubectl context verification (PASS)
  - Node ready status (PASS)
  - Docker images built in Minikube (PASS)
  - Helm chart linting (PASS)
  - Namespace creation (PASS)
  - Secret creation with 3 keys (PASS)
  - Helm install todo-chatbot (PASS)
  - Backend pod 1/1 Running (PASS)
  - Frontend pod 1/1 Running (PASS)
  - Health probes configured (PASS)
  - Resource limits verified (PASS)
  - Port-forward access (PASS)
  - Environment variables from secret (PASS)
  - Verification script execution (PASS)
---

## Prompt

/sp.implement chunk-d

You are strictly following the Constitution of Phase IV. And used approved Chunk D spec. And used approved Chunk D implementation plan. And used approved Chunk D tasks list.

Now implement the tasks for Chunk D: Deployment & Service Configuration one by one.

Emphasize skill: 5. Cloud-Native Best Practices & AIOps Mindset

Use Helm Chart Agent and kubectl-ai for deployment commands.

Rules:
- Output only bash commands, YAML snippets, or kubectl/helm commands in ```bash or ```yaml blocks.
- Include secret creation, helm install/upgrade, port-forward/minikube service commands.
- Verification steps (get pods, logs, describe).

Start with Task 1.

## Response snapshot

Completed all 65 tasks across 8 phases for Chunk D: Deployment & Service Configuration.

### Phase 1: Setup (T001-T010)
- Verified Minikube running with Docker driver
- Verified kubectl context and node ready
- Enabled ingress and metrics-server addons
- Verified kubectl-ai availability

### Phase 2: Secrets Creation - US2 (T011-T017)
- Created namespace `todo-app`
- Created `todo-secrets` with GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET
- Created helper script `scripts/deploy/create-secrets.sh`

### Phase 3: Helm Deployment - US1 (T018-T028)
- Created complete Helm chart structure
- Fixed backend CrashLoopBackOff (permission issue with pip install path)
- Successfully deployed with `helm install todo-chatbot ./helm/todo-chatbot -n todo-app --wait`

### Phase 4: Frontend Access - US3 (T029-T036)
- Verified frontend accessible via port-forward on localhost:3000
- Verified minikube service command works

### Phase 5: Health Verification - US4 (T037-T045)
- Verified readiness and liveness probes configured
- Fixed probe paths from /health to /health/ for FastAPI redirect
- Verified resource limits and scaling

### Phase 6: Troubleshooting - US5 (T046-T052)
- Created comprehensive troubleshooting documentation
- Documented kubectl-ai commands for diagnosis

### Phase 7: E2E Testing (T053-T059)
- Verified chat UI loads
- Verified backend logs show activity

### Phase 8: Documentation (T060-T065)
- Created deploy.sh and verify.sh scripts
- Created DEPLOYMENT.md and TROUBLESHOOTING-DEPLOYMENT.md

### Final Deployment State
```
Namespace: todo-app (Active)
Secret: todo-secrets (3 keys)
Helm Release: todo-chatbot (deployed, revision 1)
Backend: todo-backend-65fb4d8495-vcz7x (1/1 Running)
Frontend: todo-frontend-54f99c4796-6wphr (1/1 Running)
Services: backend (ClusterIP:8000), frontend (NodePort:30080)
```

## Outcome

- Impact: Successfully deployed Todo AI Chatbot to Kubernetes with Helm, establishing cloud-native deployment foundation
- Tests: All 65 tasks completed, verification script passes 14/14 checks
- Files: 17 files created/modified including Dockerfiles, Helm chart, deployment scripts, and documentation
- Next prompts: Chunk E (AIOps Troubleshooting) implementation
- Reflection: Key learning - non-root containers require careful pip install path configuration; FastAPI redirects /health to /health/ requiring probe path adjustment

## Evaluation notes (flywheel)

- Failure modes observed: Backend CrashLoopBackOff due to permission denied on /root/.local when running as non-root user; Health probe failures due to 307 redirect
- Graders run and results (PASS/FAIL): verify.sh 14/14 PASS, helm lint PASS, kubectl get pods PASS
- Prompt variant (if applicable): N/A
- Next experiment (smallest change to try): Consider adding startup probes for slower initialization scenarios
