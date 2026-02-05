# Feature Specification: Docker Containerization (Chunk A)

**Feature Branch**: `011-docker-containerization`
**Created**: 2026-01-30
**Status**: Draft
**Phase**: IV (Local Kubernetes Deployment)
**Input**: Containerize Phase III Todo Chatbot (FastAPI backend + Next.js frontend) using Docker with AI-assisted tooling (Gordon)

## Overview

This specification defines the containerization strategy for the Todo AI Chatbot application. Both the FastAPI backend and Next.js frontend will be packaged as production-grade Docker images using multi-stage builds, following the Phase IV constitution's AI-Assisted DevOps principles.

## User Scenarios & Testing

### User Story 1 - Backend Container Build (Priority: P1)

A DevOps engineer needs to build a production-ready Docker image for the FastAPI backend that includes all dependencies, handles environment variables securely, and provides health monitoring.

**Why this priority**: The backend is the core of the application - it handles AI chat processing and database operations. Without a working backend container, the entire system is non-functional.

**Independent Test**: Can be fully tested by building the image and running `docker run` with environment variables, then hitting the health endpoint.

**Acceptance Scenarios**:

1. **Given** the backend source code and Dockerfile exist, **When** `docker build -t todo-backend:local ./backend` is executed, **Then** the image builds successfully without errors and is under 500MB in size.

2. **Given** a built backend image, **When** the container runs with required environment variables (GEMINI_API_KEY, DATABASE_URL, BETTER_AUTH_SECRET), **Then** the FastAPI server starts and responds on port 8000.

3. **Given** a running backend container, **When** the `/health` endpoint is called, **Then** it returns HTTP 200 within 5 seconds indicating the service is ready.

4. **Given** the Dockerfile uses multi-stage build, **When** the final image is inspected, **Then** it contains only runtime dependencies (no dev tools, test files, or cache).

---

### User Story 2 - Frontend Container Build (Priority: P1)

A DevOps engineer needs to build a production-ready Docker image for the Next.js frontend that serves the static build with server-side rendering support.

**Why this priority**: The frontend is the user-facing component. Users cannot interact with the chatbot without the frontend container.

**Independent Test**: Can be fully tested by building the image and running `docker run`, then accessing the UI in a browser.

**Acceptance Scenarios**:

1. **Given** the frontend source code and Dockerfile exist, **When** `docker build -t todo-frontend:local ./frontend` is executed, **Then** the image builds successfully without errors and is under 300MB in size.

2. **Given** a built frontend image, **When** the container runs with NEXT_PUBLIC_API_URL configured, **Then** the Next.js server starts and serves the application on port 3000.

3. **Given** a running frontend container, **When** the root URL `/` is accessed, **Then** it returns the chat UI page with HTTP 200.

4. **Given** the frontend uses Next.js standalone output, **When** the final image is inspected, **Then** it contains only the optimized standalone build (not node_modules).

---

### User Story 3 - AI-Assisted Dockerfile Generation (Priority: P2)

A DevOps engineer wants to use Docker AI Agent (Gordon) to generate or optimize Dockerfiles, ensuring best practices are followed.

**Why this priority**: AI-assisted tooling accelerates development and ensures best practices, but manual Dockerfile creation is an acceptable fallback.

**Independent Test**: Can test by invoking Gordon commands and verifying suggestions are actionable.

**Acceptance Scenarios**:

1. **Given** Docker Desktop with Gordon is available, **When** `docker ai "Create optimized Dockerfile for FastAPI"` is executed, **Then** Gordon provides a valid multi-stage Dockerfile suggestion.

2. **Given** Gordon is unavailable, **When** the standard Dockerfiles are used, **Then** they follow the same multi-stage pattern and security practices as Gordon would suggest.

3. **Given** a built image, **When** `docker ai "Analyze todo-backend:local for optimizations"` is executed, **Then** Gordon provides actionable suggestions for image size or security improvements.

---

### User Story 4 - Local Container Testing (Priority: P2)

A developer needs to run both containers locally to verify they work together before Kubernetes deployment.

**Why this priority**: Local verification catches integration issues early, reducing debugging time in Kubernetes.

**Independent Test**: Can test by running both containers with docker-compose or manual docker run commands.

**Acceptance Scenarios**:

1. **Given** both images are built, **When** backend runs on port 8000 and frontend runs on port 3000 with correct API_URL, **Then** the frontend can successfully communicate with the backend.

2. **Given** containers are running, **When** a chat message is sent via the frontend, **Then** it is processed by the backend and returns an AI response.

3. **Given** the backend container restarts, **When** the health check runs, **Then** Kubernetes (or Docker) can detect the restart and wait for readiness.

---

### Edge Cases

- What happens when GEMINI_API_KEY is missing or invalid? → Backend should start but return clear error on chat requests
- What happens when DATABASE_URL is unreachable? → Backend health check should fail, indicating unhealthy state
- What happens when frontend cannot reach backend? → Frontend should display user-friendly connection error
- What happens when disk space is low during build? → Build should fail gracefully with clear error message
- What happens with very long build times? → Multi-stage caching should minimize rebuild time to under 2 minutes for incremental changes

## Requirements

### Functional Requirements

#### Backend Dockerfile Requirements

- **FR-001**: Backend Dockerfile MUST use multi-stage build with separate `builder` and `runtime` stages
- **FR-002**: Backend image MUST use `python:3.11-slim` as the base image for minimal size
- **FR-003**: Backend Dockerfile MUST copy only `requirements.txt` first to leverage layer caching
- **FR-004**: Backend runtime stage MUST NOT include dev dependencies (pytest, black, flake8, mypy)
- **FR-005**: Backend Dockerfile MUST expose port 8000
- **FR-006**: Backend Dockerfile MUST include HEALTHCHECK instruction using `/health` endpoint
- **FR-007**: Backend Dockerfile MUST NOT hardcode any secrets (use ENV for runtime injection)
- **FR-008**: Backend CMD MUST use uvicorn with `--host 0.0.0.0` for container networking

#### Frontend Dockerfile Requirements

- **FR-009**: Frontend Dockerfile MUST use multi-stage build with `builder` and `runtime` stages
- **FR-010**: Frontend image MUST use `node:20-alpine` as the base image for minimal size
- **FR-011**: Frontend Dockerfile MUST use Next.js standalone output mode for optimized production build
- **FR-012**: Frontend Dockerfile MUST copy static assets and public folder to runtime stage
- **FR-013**: Frontend Dockerfile MUST expose port 3000
- **FR-014**: Frontend CMD MUST run the standalone server.js file
- **FR-015**: Frontend MUST accept NEXT_PUBLIC_API_URL at build time via ARG

#### .dockerignore Requirements

- **FR-016**: Both backend and frontend MUST have .dockerignore files
- **FR-017**: Backend .dockerignore MUST exclude: .venv, venv, __pycache__, .pytest_cache, *.pyc, .env, tests/, .git
- **FR-018**: Frontend .dockerignore MUST exclude: node_modules, .next (local), .git, *.log, .env.local

#### AI-Assisted Tooling Requirements

- **FR-019**: Docker AI Agent (Gordon) SHOULD be used for Dockerfile generation when available
- **FR-020**: Gordon SHOULD be used for image analysis and optimization suggestions
- **FR-021**: All Gordon interactions MUST be documented in README for learning purposes
- **FR-022**: Standard optimized Dockerfiles MUST be available as fallback when Gordon is unavailable

### Key Entities

- **Docker Image (Backend)**: todo-backend:local - FastAPI application with Gemini SDK
- **Docker Image (Frontend)**: todo-frontend:local - Next.js chat UI in standalone mode
- **Dockerfile**: Build instructions defining multi-stage build process
- **.dockerignore**: File exclusion list for build context optimization
- **Health Endpoint**: `/health` route for container health monitoring

## Success Criteria

### Measurable Outcomes

- **SC-001**: Backend Docker image builds successfully in under 5 minutes on first build
- **SC-002**: Frontend Docker image builds successfully in under 5 minutes on first build
- **SC-003**: Backend image size is under 500MB (target: ~300MB with multi-stage)
- **SC-004**: Frontend image size is under 300MB (target: ~150MB with standalone)
- **SC-005**: Incremental rebuilds (code change only) complete in under 2 minutes due to layer caching
- **SC-006**: Backend container starts and passes health check within 30 seconds
- **SC-007**: Frontend container starts and serves UI within 20 seconds
- **SC-008**: Both containers run successfully with `docker run` using environment variables
- **SC-009**: Chat functionality works end-to-end when both containers are running locally
- **SC-010**: At least one Gordon interaction is documented (or fallback reason documented)

## Assumptions

1. Docker Desktop is installed and running on the development machine
2. Docker AI Agent (Gordon) may or may not be available - fallback Dockerfiles are provided
3. Backend uses external Neon PostgreSQL (no local database in container)
4. Frontend uses Next.js 16 with standalone output support
5. Both applications are already working locally before containerization
6. Environment variables will be injected at runtime (not baked into images)

## Dependencies

- Phase III Todo Chatbot codebase (backend + frontend) must be functional
- Docker Desktop v4.x or later
- Optional: Docker AI Agent (Gordon) for AI-assisted containerization
- Network access to Docker Hub for base images

## Out of Scope

- Docker Compose configuration (covered in Chunk B: Helm Charts)
- Kubernetes deployment (covered in Chunk B)
- CI/CD pipeline for automated builds
- Image registry push (local images only for this chunk)
- SSL/TLS configuration inside containers
- Multi-architecture builds (arm64/amd64)

## Technical Notes

### Backend Dockerfile Structure

```
Stage 1 (builder):
- FROM python:3.11-slim
- Install build dependencies
- Copy requirements.txt
- pip install (production deps only)

Stage 2 (runtime):
- FROM python:3.11-slim
- Copy installed packages from builder
- Copy application source
- EXPOSE 8000
- HEALTHCHECK
- CMD uvicorn
```

### Frontend Dockerfile Structure

```
Stage 1 (builder):
- FROM node:20-alpine
- Copy package*.json
- npm ci
- Copy source
- npm run build (standalone output)

Stage 2 (runtime):
- FROM node:20-alpine
- Copy standalone build
- Copy static assets
- Copy public folder
- EXPOSE 3000
- CMD node server.js
```

### Environment Variables

| Variable | Container | Required | Description |
|----------|-----------|----------|-------------|
| GEMINI_API_KEY | Backend | Yes | Google Gemini API key |
| DATABASE_URL | Backend | Yes | Neon PostgreSQL connection string |
| BETTER_AUTH_SECRET | Backend | Yes | JWT signing secret |
| NEXT_PUBLIC_API_URL | Frontend | Yes | Backend API URL for chat requests |

### Gordon AI Agent Commands (When Available)

```bash
# Generate Dockerfile
docker ai "Create a production Dockerfile for FastAPI app with multi-stage build, python 3.11-slim base, healthcheck on /health"

# Analyze built image
docker ai "Analyze todo-backend:local image and suggest size optimizations"

# Security scan
docker ai "Check todo-backend:local for security vulnerabilities"
```
