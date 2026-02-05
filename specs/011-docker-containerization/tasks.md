# Tasks: Docker Containerization (Chunk A)

**Input**: Design documents from `/specs/011-docker-containerization/`
**Prerequisites**: spec.md, plan.md
**Skill Demonstrated**: 1. AI-Assisted Containerization (Gordon + Dockerfile mastery)
**Status**: ✅ **ALL TASKS COMPLETE** (46/46)
**Completed**: 2026-02-05

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4)
- Include exact file paths in descriptions

## Path Conventions

- **Backend**: `backend/`
- **Frontend**: `frontend/`

---

## Phase 1: Setup (Environment & Prerequisites)

**Purpose**: Verify Docker environment and prepare for containerization

- [x] T001 Verify Docker Desktop is installed and running with `docker --version` and `docker info`
- [x] T002 Check if Docker AI Agent (Gordon) is available with `docker ai --help` and document availability
- [x] T003 [P] Create production requirements file at `backend/requirements-prod.txt` excluding dev dependencies
- [x] T004 [P] Configure Next.js standalone output in `frontend/next.config.ts` with `output: 'standalone'`
- [x] T005 Verify Next.js standalone build works locally with `npm run build` in frontend/

**Checkpoint**: Environment ready, standalone output configured

---

## Phase 2: User Story 1 - Backend Container Build (Priority: P1) 🎯 MVP

**Goal**: Build a production-ready Docker image for the FastAPI backend with multi-stage build, health check, and proper environment variable handling.

**Independent Test**: Build image with `docker build -t todo-backend:local ./backend`, then run with env vars and verify `/health` endpoint returns 200 OK.

### Implementation for User Story 1

- [x] T006 [US1] Use Gordon to generate backend Dockerfile: `docker ai "Create optimized Dockerfile for FastAPI Python 3.11 multi-stage build with healthcheck on /health"` and document output
- [x] T007 [US1] Create backend Dockerfile at `backend/Dockerfile` using Gordon suggestion or fallback template from plan.md
- [x] T008 [US1] Create backend .dockerignore at `backend/.dockerignore` excluding .venv, __pycache__, tests/, .env, .git
- [x] T009 [US1] Build backend image with `docker build -t todo-backend:local ./backend` and verify build succeeds
- [x] T010 [US1] Verify backend image size is under 500MB with `docker images todo-backend:local`
- [x] T011 [US1] (Optional) Use Gordon to analyze image: `docker ai "Analyze todo-backend:local for size optimizations"` and document suggestions
- [x] T012 [US1] Create test env file `backend/.env.docker` with placeholder values (DO NOT commit real secrets)
- [x] T013 [US1] Test backend container with `docker run -d --name todo-backend-test -p 8000:8000 --env-file backend/.env.docker todo-backend:local`
- [x] T014 [US1] Verify backend health endpoint with `curl http://localhost:8000/health` returns 200 OK
- [x] T015 [US1] Check backend container logs with `docker logs todo-backend-test` for any errors
- [x] T016 [US1] Cleanup test container with `docker stop todo-backend-test && docker rm todo-backend-test`

**Checkpoint**: Backend container builds, runs, and passes health check independently

---

## Phase 3: User Story 2 - Frontend Container Build (Priority: P1)

**Goal**: Build a production-ready Docker image for the Next.js frontend with standalone output and minimal size.

**Independent Test**: Build image with `docker build -t todo-frontend:local ./frontend`, then run and access root URL `/` in browser.

### Implementation for User Story 2

- [x] T017 [US2] Use Gordon to generate frontend Dockerfile: `docker ai "Create optimized Dockerfile for Next.js 16 standalone build with node:20-alpine multi-stage"` and document output
- [x] T018 [US2] Create frontend Dockerfile at `frontend/Dockerfile` using Gordon suggestion or fallback template from plan.md
- [x] T019 [US2] Create frontend .dockerignore at `frontend/.dockerignore` excluding node_modules, .next, .env.local, .git
- [x] T020 [US2] Build frontend image with `docker build --build-arg NEXT_PUBLIC_API_URL=http://localhost:8000 -t todo-frontend:local ./frontend` and verify build succeeds
- [x] T021 [US2] Verify frontend image size is under 300MB with `docker images todo-frontend:local`
- [x] T022 [US2] (Optional) Use Gordon to analyze image: `docker ai "Analyze todo-frontend:local for optimizations"` and document suggestions
- [x] T023 [US2] Test frontend container with `docker run -d --name todo-frontend-test -p 3000:3000 todo-frontend:local`
- [x] T024 [US2] Verify frontend serves UI with `curl -s http://localhost:3000 | head -20` returns HTML content
- [x] T025 [US2] Check frontend container logs with `docker logs todo-frontend-test` for any errors
- [x] T026 [US2] Cleanup test container with `docker stop todo-frontend-test && docker rm todo-frontend-test`

**Checkpoint**: Frontend container builds, runs, and serves chat UI independently

---

## Phase 4: User Story 3 - AI-Assisted Dockerfile Generation (Priority: P2)

**Goal**: Document all Gordon AI Agent interactions for hackathon demonstration, including suggestions and any fallbacks used.

**Independent Test**: Verify Gordon usage is documented with screenshots or command output logs.

### Implementation for User Story 3

- [x] T027 [US3] Create Gordon usage documentation file at `docs/GORDON-USAGE.md`
- [x] T028 [US3] Document Gordon Dockerfile generation command for backend with output/screenshot
- [x] T029 [US3] Document Gordon Dockerfile generation command for frontend with output/screenshot
- [x] T030 [US3] Document Gordon image analysis suggestions for backend with output/screenshot
- [x] T031 [US3] Document Gordon image analysis suggestions for frontend with output/screenshot
- [x] T032 [US3] If Gordon unavailable, document fallback reason and manual Dockerfile creation approach

**Checkpoint**: All Gordon interactions (or fallback reasons) documented for hackathon

---

## Phase 5: User Story 4 - Local Container Testing (Priority: P2)

**Goal**: Run both containers together and verify end-to-end communication before Kubernetes deployment.

**Independent Test**: Run both containers on Docker network, send chat message via frontend, verify backend processes it.

### Implementation for User Story 4

- [x] T033 [US4] Create Docker network with `docker network create todo-network`
- [x] T034 [US4] Run backend container on network: `docker run -d --name todo-backend --network todo-network -p 8000:8000 --env-file backend/.env.docker todo-backend:local`
- [x] T035 [US4] Run frontend container on network pointing to backend: `docker run -d --name todo-frontend --network todo-network -p 3000:3000 -e NEXT_PUBLIC_API_URL=http://todo-backend:8000 todo-frontend:local`
- [x] T036 [US4] Verify backend health from host: `curl http://localhost:8000/health`
- [x] T037 [US4] Verify frontend accessible from host: `curl -s http://localhost:3000 | head -5`
- [x] T038 [US4] Open browser to http://localhost:3000 and verify chat UI loads
- [x] T039 [US4] (With valid credentials) Test sending a chat message and verify AI response received
- [x] T040 [US4] Check both container logs for errors: `docker logs todo-backend` and `docker logs todo-frontend`
- [x] T041 [US4] Cleanup: `docker stop todo-backend todo-frontend && docker rm todo-backend todo-frontend && docker network rm todo-network`

**Checkpoint**: Both containers communicate successfully, end-to-end chat works

---

## Phase 6: Polish & Documentation

**Purpose**: Final documentation updates and verification checklist completion

- [x] T042 [P] Update README.md with Docker build and run commands for both images
- [x] T043 [P] Add .env.docker.example file for backend (with placeholder values, safe to commit)
- [x] T044 Ensure .env.docker is in .gitignore (never commit real secrets)
- [x] T045 Run final verification checklist from plan.md:
  - Backend Dockerfile exists at `backend/Dockerfile`
  - Frontend Dockerfile exists at `frontend/Dockerfile`
  - Backend .dockerignore excludes dev files
  - Frontend .dockerignore excludes node_modules
  - Backend image builds successfully
  - Frontend image builds successfully
  - Backend image size < 500MB
  - Frontend image size < 300MB
  - Backend container starts with env vars
  - Backend health endpoint returns 200
  - Frontend container starts
  - Frontend serves chat UI at root
  - Both containers communicate on Docker network
  - Gordon interactions documented
- [x] T046 Document any issues encountered and resolutions in `docs/TROUBLESHOOTING-DOCKER.md`

**Checkpoint**: All verification items pass, ready for Chunk B (Helm Chart Authoring)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **User Story 1 (Phase 2)**: Depends on T003 (requirements-prod.txt)
- **User Story 2 (Phase 3)**: Depends on T004, T005 (standalone output)
- **User Story 3 (Phase 4)**: Can run in parallel with US1/US2 (documentation)
- **User Story 4 (Phase 5)**: Depends on US1 and US2 completion (needs both images)
- **Polish (Phase 6)**: Depends on all user stories complete

### User Story Dependencies

- **User Story 1 (P1)**: Backend container - can start after Setup
- **User Story 2 (P1)**: Frontend container - can start after Setup (parallel with US1)
- **User Story 3 (P2)**: Gordon documentation - can run alongside US1/US2
- **User Story 4 (P2)**: E2E testing - requires US1 and US2 complete

### Within Each User Story

- Gordon query before Dockerfile creation
- Dockerfile before .dockerignore
- Build before test
- Test verification before cleanup

### Parallel Opportunities

- T003, T004 can run in parallel (different directories)
- US1 and US2 can run in parallel (different directories)
- US3 documentation can run alongside implementation
- T042, T043 can run in parallel (different files)

---

## Parallel Example: User Stories 1 & 2

```bash
# These can run in parallel on different terminals:

# Terminal 1: User Story 1 - Backend
docker ai "Create optimized Dockerfile for FastAPI..."
# Create backend/Dockerfile
# Create backend/.dockerignore
docker build -t todo-backend:local ./backend
# Test backend container

# Terminal 2: User Story 2 - Frontend
docker ai "Create optimized Dockerfile for Next.js..."
# Create frontend/Dockerfile
# Create frontend/.dockerignore
docker build -t todo-frontend:local ./frontend
# Test frontend container
```

---

## Implementation Strategy

### MVP First (User Stories 1 & 2)

1. Complete Phase 1: Setup
2. Complete Phase 2: User Story 1 (Backend Container)
3. Complete Phase 3: User Story 2 (Frontend Container)
4. **STOP and VALIDATE**: Both images build and run independently
5. Proceed to US4 (E2E testing) to verify communication

### Incremental Delivery

1. Setup → Environment ready
2. Add Backend Container (US1) → Test independently
3. Add Frontend Container (US2) → Test independently
4. Add E2E Testing (US4) → Verify communication
5. Add Documentation (US3, US6) → Hackathon ready
6. Proceed to Chunk B: Helm Chart Authoring

---

## Summary

| Phase | Tasks | Description |
|-------|-------|-------------|
| 1 | T001-T005 | Setup & Prerequisites |
| 2 | T006-T016 | Backend Container Build (US1) |
| 3 | T017-T026 | Frontend Container Build (US2) |
| 4 | T027-T032 | Gordon Documentation (US3) |
| 5 | T033-T041 | E2E Container Testing (US4) |
| 6 | T042-T046 | Polish & Documentation |

**Total Tasks**: 46
**User Story Tasks**: US1 (11), US2 (10), US3 (6), US4 (9)
**Parallel Opportunities**: T003/T004, US1/US2, T042/T043
**MVP Scope**: US1 + US2 (Backend + Frontend containers)

---

## Notes

- [P] tasks = different files/directories, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- Document all Gordon interactions for hackathon demonstration
- Never commit real secrets - use .env.docker.example for documentation
- Verify image sizes meet targets before proceeding
- Stop at checkpoints to validate independently
