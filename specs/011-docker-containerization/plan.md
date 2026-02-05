# Implementation Plan: Docker Containerization (Chunk A)

**Branch**: `011-docker-containerization` | **Date**: 2026-01-31 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/011-docker-containerization/spec.md`
**Skill Demonstrated**: 1. AI-Assisted Containerization (Gordon + Dockerfile mastery)

## Summary

Containerize the Phase III Todo AI Chatbot (FastAPI backend + Next.js frontend) using Docker with AI-assisted tooling (Gordon). This plan implements multi-stage builds for optimized production images, proper .dockerignore files for build context optimization, and local testing procedures with environment variable injection.

## Technical Context

**Language/Version**: Python 3.11 (Backend), Node 20 (Frontend)
**Primary Dependencies**: FastAPI, Uvicorn, SQLModel, google-genai (Backend); Next.js 16, React 19, better-auth (Frontend)
**Storage**: External Neon PostgreSQL (no local DB in container)
**Testing**: `docker run` with environment variables, health endpoint verification
**Target Platform**: Linux containers (Docker Desktop / Minikube)
**Project Type**: Web application (frontend + backend)
**Performance Goals**: Backend image <500MB, Frontend image <300MB, Build <5 min
**Constraints**: Stateless containers, secrets via environment variables only
**Scale/Scope**: Local development, single replica per service

## Constitution Check

*GATE: Must pass before implementation. Per Phase IV Constitution.*

| Principle | Compliance | Evidence |
|-----------|------------|----------|
| I. Spec-Driven Development | PASS | This plan derived from approved spec.md |
| II. AI-Assisted DevOps First | PASS | Gordon usage documented throughout |
| III. Stateless Container Design | PASS | No persistent volumes, external DB only |
| IV. Security Through Secrets | PASS | Env vars injected at runtime, never baked |
| V. Resource-Efficient | PASS | Multi-stage builds minimize image size |
| VI. Production-Ready Config | PASS | HEALTHCHECK instructions included |
| VII. Iterative Refinement | PASS | Troubleshooting steps documented |

## Project Structure

### Documentation (this feature)

```text
specs/011-docker-containerization/
├── spec.md              # Feature specification (exists)
├── plan.md              # This file
├── research.md          # Phase 0 research (below)
├── checklists/          # Validation checklists (exists)
└── tasks.md             # Phase 2 output (/sp.tasks command)
```

### Source Code (repository root)

```text
backend/
├── Dockerfile           # Multi-stage Python build (TO CREATE)
├── .dockerignore        # Build context exclusions (TO CREATE)
├── requirements.txt     # Production dependencies (EXISTS)
├── main.py              # FastAPI entrypoint (EXISTS)
└── src/                 # Application source (EXISTS)

frontend/
├── Dockerfile           # Multi-stage Node build (TO CREATE)
├── .dockerignore        # Build context exclusions (TO CREATE)
├── package.json         # Dependencies (EXISTS, MODIFY for standalone)
├── next.config.ts       # Next.js config (EXISTS, MODIFY for standalone)
└── src/                 # Application source (EXISTS)
```

---

# Chunk A Implementation Plan

## Phase 0: Prerequisites & Research

### Step 1: Verify Docker Environment

**Description**: Ensure Docker Desktop is installed and running with Gordon AI Agent available.

**Actions**:
```bash
# 1.1 Check Docker version
docker --version
# Expected: Docker version 24.x or later

# 1.2 Check Docker daemon is running
docker info | head -20

# 1.3 Check if Gordon (Docker AI Agent) is available
docker ai --help
# If unavailable, document fallback to manual Dockerfiles
```

**Verification**: Docker responds with version info. Document Gordon availability.

**Fallback**: If Gordon unavailable, proceed with manual Dockerfile creation following spec template.

---

### Step 2: Create Production Requirements File (Backend)

**Description**: Create a production-only requirements file without dev dependencies for smaller image.

**Actions**:
```bash
# 2.1 Create requirements-prod.txt excluding dev/test dependencies
cd backend
cat > requirements-prod.txt << 'EOF'
fastapi==0.115.0
python-dotenv==1.0.1
google-genai>=1.0.0
google-api-core>=2.0.0
sqlmodel==0.0.22
asyncpg==0.30.0
aiosqlite==0.20.0
pydantic==2.9.2
pyjwt==2.9.0
python-jose[cryptography]==3.3.0
uvicorn[standard]==0.32.0
sqlalchemy==2.0.35
python-multipart==0.0.20
EOF
```

**Verification**: File exists with only production dependencies (no pytest, black, flake8, mypy).

---

### Step 3: Enable Next.js Standalone Output (Frontend)

**Description**: Configure Next.js to produce standalone output for optimized Docker builds.

**Actions**:
```typescript
// 3.1 Update frontend/next.config.ts
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: 'standalone',
};

export default nextConfig;
```

**Verification**: Run `npm run build` locally and confirm `.next/standalone` directory is created.

---

## Phase 1: AI-Assisted Dockerfile Generation

### Step 4: Generate Backend Dockerfile with Gordon

**Description**: Use Docker AI Agent (Gordon) to generate an optimized Dockerfile for FastAPI.

**Actions**:
```bash
# 4.1 Use Gordon to generate Dockerfile (if available)
docker ai "Create a production Dockerfile for a FastAPI Python 3.11 app with:
- Multi-stage build (builder and runtime stages)
- python:3.11-slim base image
- Copy requirements-prod.txt first for layer caching
- Install production dependencies only
- Copy application source
- Expose port 8000
- HEALTHCHECK using /health endpoint
- CMD with uvicorn main:app --host 0.0.0.0 --port 8000"

# 4.2 Save Gordon output for documentation
# Screenshot or copy the suggestion

# 4.3 Create backend/Dockerfile based on Gordon suggestion (or fallback)
```

**Gordon Fallback** (if Gordon unavailable):
```dockerfile
# backend/Dockerfile
# Multi-stage build for FastAPI Todo Chatbot Backend

# Stage 1: Builder - Install dependencies
FROM python:3.11-slim AS builder

WORKDIR /app

# Install build dependencies (if any native extensions needed)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy only requirements first (layer caching)
COPY requirements-prod.txt .

# Install Python dependencies
RUN pip install --no-cache-dir --user -r requirements-prod.txt

# Stage 2: Runtime - Minimal production image
FROM python:3.11-slim AS runtime

WORKDIR /app

# Copy installed packages from builder
COPY --from=builder /root/.local /root/.local

# Ensure scripts in .local are usable
ENV PATH=/root/.local/bin:$PATH

# Copy application source
COPY main.py .
COPY src/ ./src/

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Run the application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**Verification**: Dockerfile syntax is valid, multi-stage pattern used.

---

### Step 5: Create Backend .dockerignore

**Description**: Create .dockerignore to exclude unnecessary files from build context.

**Actions**:
```bash
# 5.1 Create backend/.dockerignore
cat > backend/.dockerignore << 'EOF'
# Virtual environments
.venv/
venv/
.env

# Python cache
__pycache__/
*.py[cod]
*$py.class
.pytest_cache/

# IDE
.idea/
.vscode/
*.swp
*.swo

# Testing
tests/
test_*.py
pytest.ini
.coverage
htmlcov/

# Development files
*.md
*.log
.git/
.gitignore

# Build artifacts
*.egg-info/
dist/
build/

# Local database (dev only)
*.db
todo_dev.db

# Alembic (handled separately if needed)
alembic/
alembic.ini
EOF
```

**Verification**: File exists with all exclusions per FR-017.

---

### Step 6: Generate Frontend Dockerfile with Gordon

**Description**: Use Docker AI Agent (Gordon) to generate an optimized Dockerfile for Next.js.

**Actions**:
```bash
# 6.1 Use Gordon to generate Dockerfile (if available)
docker ai "Create a production Dockerfile for a Next.js 16 app with:
- Multi-stage build (builder and runtime stages)
- node:20-alpine base image
- Copy package*.json first for layer caching
- npm ci for installation
- npm run build with standalone output
- Copy only .next/standalone, .next/static, and public to runtime
- Expose port 3000
- CMD node server.js"

# 6.2 Save Gordon output for documentation
```

**Gordon Fallback** (if Gordon unavailable):
```dockerfile
# frontend/Dockerfile
# Multi-stage build for Next.js Todo Chatbot Frontend

# Stage 1: Dependencies
FROM node:20-alpine AS deps
WORKDIR /app

# Copy package files
COPY package.json package-lock.json* ./
COPY .npmrc ./

# Install dependencies
RUN npm ci

# Stage 2: Builder
FROM node:20-alpine AS builder
WORKDIR /app

# Copy dependencies
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build argument for API URL (build-time)
ARG NEXT_PUBLIC_API_URL=http://localhost:8000
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL

# Build the application
RUN npm run build

# Stage 3: Runtime
FROM node:20-alpine AS runtime
WORKDIR /app

ENV NODE_ENV=production

# Copy standalone build
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public

# Expose port
EXPOSE 3000

# Set hostname to allow external connections
ENV HOSTNAME="0.0.0.0"

# Start the server
CMD ["node", "server.js"]
```

**Verification**: Dockerfile syntax is valid, standalone output pattern used.

---

### Step 7: Create Frontend .dockerignore

**Description**: Create .dockerignore to exclude unnecessary files from build context.

**Actions**:
```bash
# 7.1 Create frontend/.dockerignore
cat > frontend/.dockerignore << 'EOF'
# Dependencies (will be installed fresh)
node_modules/

# Build output (local builds)
.next/
out/

# Environment files
.env
.env.local
.env.*.local

# IDE
.idea/
.vscode/
*.swp

# Git
.git/
.gitignore

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Testing
coverage/
.jest/

# Documentation
*.md

# OS files
.DS_Store
Thumbs.db

# SWC cache
.swc/
EOF
```

**Verification**: File exists with all exclusions per FR-018.

---

## Phase 2: Build & Tag Images

### Step 8: Build Backend Docker Image

**Description**: Build the backend image with proper tagging.

**Actions**:
```bash
# 8.1 Build backend image
cd backend
docker build -t todo-backend:local .

# 8.2 Verify image size
docker images todo-backend:local
# Expected: Under 500MB (target ~300MB with multi-stage)

# 8.3 (Optional) Use Gordon to analyze the built image
docker ai "Analyze todo-backend:local image and suggest size optimizations"
```

**Verification**:
- Build completes without errors
- Image size under 500MB
- No dev dependencies in final image

---

### Step 9: Build Frontend Docker Image

**Description**: Build the frontend image with proper tagging.

**Actions**:
```bash
# 9.1 Build frontend image with API URL argument
cd frontend
docker build \
  --build-arg NEXT_PUBLIC_API_URL=http://host.docker.internal:8000 \
  -t todo-frontend:local .

# 9.2 Verify image size
docker images todo-frontend:local
# Expected: Under 300MB (target ~150MB with standalone)

# 9.3 (Optional) Use Gordon to analyze the built image
docker ai "Analyze todo-frontend:local image and suggest optimizations"
```

**Verification**:
- Build completes without errors
- Image size under 300MB
- Only standalone output in final image

---

## Phase 3: Local Testing with Environment Injection

### Step 10: Test Backend Container

**Description**: Run the backend container with required environment variables and verify functionality.

**Actions**:
```bash
# 10.1 Create .env.docker for testing (DO NOT COMMIT)
cat > backend/.env.docker << 'EOF'
GEMINI_API_KEY=your-gemini-api-key
DATABASE_URL=postgresql://user:pass@host/db?sslmode=require
BETTER_AUTH_SECRET=your-32-character-secret-key-here
EOF

# 10.2 Run backend container
docker run -d \
  --name todo-backend-test \
  -p 8000:8000 \
  --env-file backend/.env.docker \
  todo-backend:local

# 10.3 Wait for startup and check health
sleep 5
curl http://localhost:8000/health
# Expected: {"status":"healthy"} or similar

# 10.4 Check container logs
docker logs todo-backend-test

# 10.5 Cleanup
docker stop todo-backend-test && docker rm todo-backend-test
```

**Verification**:
- Container starts without errors
- Health endpoint returns 200 OK
- No secrets visible in logs

---

### Step 11: Test Frontend Container

**Description**: Run the frontend container and verify it serves the UI.

**Actions**:
```bash
# 11.1 Run frontend container
docker run -d \
  --name todo-frontend-test \
  -p 3000:3000 \
  -e NEXT_PUBLIC_API_URL=http://host.docker.internal:8000 \
  todo-frontend:local

# 11.2 Wait for startup
sleep 10

# 11.3 Test frontend is accessible
curl -s http://localhost:3000 | head -20
# Expected: HTML content with chat UI

# 11.4 Check container logs
docker logs todo-frontend-test

# 11.5 Cleanup
docker stop todo-frontend-test && docker rm todo-frontend-test
```

**Verification**:
- Container starts without errors
- Root URL returns HTML content
- Chat UI page loads in browser

---

### Step 12: Test End-to-End Communication

**Description**: Run both containers together and verify they can communicate.

**Actions**:
```bash
# 12.1 Create Docker network
docker network create todo-network

# 12.2 Run backend on network
docker run -d \
  --name todo-backend \
  --network todo-network \
  -p 8000:8000 \
  --env-file backend/.env.docker \
  todo-backend:local

# 12.3 Run frontend on network (pointing to backend)
docker run -d \
  --name todo-frontend \
  --network todo-network \
  -p 3000:3000 \
  -e NEXT_PUBLIC_API_URL=http://todo-backend:8000 \
  todo-frontend:local

# 12.4 Test end-to-end
# Open http://localhost:3000 in browser
# Try sending a chat message

# 12.5 Cleanup
docker stop todo-backend todo-frontend
docker rm todo-backend todo-frontend
docker network rm todo-network
```

**Verification**:
- Both containers run on same network
- Frontend can reach backend
- Chat messages work (if credentials valid)

---

## Phase 4: Common Pitfalls & Fixes

### Common Issues Table

| Issue | Symptoms | Cause | Fix |
|-------|----------|-------|-----|
| **Build fails: package.json not found** | npm ci fails in Dockerfile | Wrong COPY path or missing file | Verify package.json exists and COPY path is correct |
| **Runtime: module not found** | Python/Node import errors | Dependencies not installed in runtime stage | Check COPY --from=builder copies all dependencies |
| **Health check fails** | Container marked unhealthy | App not listening on expected port | Verify CMD uses --host 0.0.0.0 for external access |
| **Image too large** | Size > 500MB (backend) or > 300MB (frontend) | Dev dependencies included | Use requirements-prod.txt; verify multi-stage copies only runtime |
| **Env vars not injected** | App can't connect to services | Secrets baked at build time | Use runtime -e or --env-file, not build-time ENV |
| **Frontend can't reach backend** | Network errors in browser | Wrong API URL or network isolation | Use Docker network or host.docker.internal |
| **Slow builds** | Build takes > 5 minutes | Layer cache invalidation | Copy package files before source; order Dockerfile steps by change frequency |
| **Permission denied** | Container crashes on startup | Wrong file permissions | Use non-root user or fix COPY permissions |
| **Standalone build missing** | .next/standalone not created | Next.js output not configured | Add `output: 'standalone'` to next.config.ts |
| **Port already in use** | Container fails to start | Another process using port | Stop conflicting process or use different port mapping |

---

## Verification Checklist

### Build Verification

- [ ] Backend Dockerfile exists at `backend/Dockerfile`
- [ ] Frontend Dockerfile exists at `frontend/Dockerfile`
- [ ] Backend .dockerignore excludes dev files
- [ ] Frontend .dockerignore excludes node_modules
- [ ] Backend image builds successfully
- [ ] Frontend image builds successfully
- [ ] Backend image size < 500MB
- [ ] Frontend image size < 300MB

### Runtime Verification

- [ ] Backend container starts with env vars
- [ ] Backend health endpoint returns 200
- [ ] Frontend container starts
- [ ] Frontend serves chat UI at root
- [ ] Both containers communicate on Docker network

### AI Tools Verification

- [ ] Gordon used for Dockerfile generation (or fallback documented)
- [ ] Gordon used for image analysis (or fallback documented)
- [ ] All Gordon interactions documented in README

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
3. Document all Gordon interactions for hackathon demonstration
4. Proceed to Chunk B: Helm Chart Authoring after images verified
