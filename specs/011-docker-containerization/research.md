# Research: Docker Containerization (Chunk A)

**Date**: 2026-01-31
**Spec**: [spec.md](./spec.md)
**Plan**: [plan.md](./plan.md)

## Research Questions Resolved

### R1: Python Multi-Stage Build Best Practices

**Decision**: Use two-stage build with `python:3.11-slim` base for both stages.

**Rationale**:
- `slim` variant is ~50MB smaller than full Python image
- Multi-stage separates build-time dependencies from runtime
- `--user` flag for pip avoids permission issues and isolates packages
- gcc needed in builder for some native extensions (asyncpg, cryptography)

**Alternatives Considered**:
- `python:3.11-alpine`: Rejected - musl libc causes compatibility issues with asyncpg
- `python:3.11`: Rejected - 900MB+ image size is excessive
- Single stage: Rejected - includes dev tools in production image

---

### R2: Next.js Standalone Output Configuration

**Decision**: Enable `output: 'standalone'` in next.config.ts.

**Rationale**:
- Produces self-contained build with only required dependencies
- Reduces image size from ~500MB to ~150MB
- Includes node_modules subset needed for server.js
- Works with Next.js 16+ (current version is 16.0.10)

**Alternatives Considered**:
- Default output: Rejected - requires full node_modules (~500MB+)
- Static export (`output: 'export'`): Rejected - app uses SSR/API routes

---

### R3: Docker AI Agent (Gordon) Availability

**Decision**: Use Gordon when available, provide manual fallback Dockerfiles.

**Rationale**:
- Gordon is part of Docker Desktop 4.26+ but may not be installed
- Per Phase IV Constitution: "PREFER AI-assisted tools... Fallback: Standard CLI tools when AI tools unavailable"
- Documenting Gordon usage demonstrates Skill 1 regardless of availability

**Alternatives Considered**:
- Require Gordon: Rejected - would block users without Docker AI
- Skip Gordon entirely: Rejected - misses learning opportunity

---

### R4: Health Check Implementation

**Decision**: Use HEALTHCHECK instruction in Dockerfile with Python urllib for backend.

**Rationale**:
- Native Docker HEALTHCHECK works without additional dependencies
- Python's urllib is available in slim image
- Avoids adding curl to minimize image size
- `/health` endpoint exists in FastAPI app

**Alternatives Considered**:
- Install curl: Rejected - adds ~5MB to image
- wget: Available in slim but less reliable for HTTP checks
- External healthcheck: Rejected - Dockerfile should be self-contained

---

### R5: Environment Variable Handling

**Decision**: All secrets injected at runtime via `-e` or `--env-file`, never at build time.

**Rationale**:
- Per Phase IV Constitution Principle IV: "NEVER hardcode secrets in Dockerfiles"
- Build-time secrets are baked into image layers
- Runtime injection allows same image for dev/staging/prod
- Kubernetes Secrets integration (Chunk D) requires runtime injection

**Alternatives Considered**:
- ARG for secrets: Rejected - visible in image layers
- .env in image: Rejected - security risk
- Docker secrets: Rejected - requires Swarm mode, overkill for local

---

### R6: Frontend API URL Configuration

**Decision**: Use build ARG for NEXT_PUBLIC_API_URL, overridable at runtime.

**Rationale**:
- Next.js requires NEXT_PUBLIC_ variables at build time
- Build ARG allows default while supporting override
- Runtime override via environment for Kubernetes deployment
- `host.docker.internal` works for local Docker testing

**Alternatives Considered**:
- Only build-time: Rejected - requires rebuild for different environments
- Only runtime: Rejected - NEXT_PUBLIC_ vars are embedded at build
- API proxy: Good option but adds complexity for Chunk A

---

## Technology Decisions Summary

| Decision | Choice | Confidence |
|----------|--------|------------|
| Python base image | python:3.11-slim | High |
| Node base image | node:20-alpine | High |
| Multi-stage builds | Yes, 2-3 stages | High |
| Health check method | HEALTHCHECK + urllib | Medium |
| Secrets handling | Runtime injection only | High |
| Gordon usage | Optional with fallback | High |
| Next.js output | standalone | High |

## Open Questions (None)

All research questions resolved. Ready for implementation.
