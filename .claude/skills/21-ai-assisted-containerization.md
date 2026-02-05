# AI-Assisted Containerization (Docker + Gordon AI)

## Overview
Containerizing applications using Docker with AI-assisted optimization through Docker's Gordon AI agent. This skill covers writing Dockerfiles, multi-stage builds, secure environment handling, and leveraging AI suggestions for best practices.

## Key Features
- **Multi-Stage Builds**: Optimized image sizes with separate build/runtime stages
- **Gordon AI Agent**: Intelligent Dockerfile generation and optimization suggestions
- **Secure Env Handling**: Proper secrets management without hardcoding
- **Layer Caching**: Efficient builds through strategic layer ordering
- **Health Checks**: Container health monitoring configuration

## Application in This Project
- FastAPI backend containerization (`backend/Dockerfile`)
- Next.js frontend containerization (`frontend/Dockerfile`)
- Docker Compose for local development orchestration
- Neon PostgreSQL external database connection handling
- Environment variable management for Gemini API keys

## Gordon AI Commands
```bash
# Generate optimized Dockerfile for FastAPI
docker ai "generate optimized Dockerfile for FastAPI with Python 3.12 and external PostgreSQL"

# Suggest best practices for Next.js
docker ai "best Dockerfile practices for Next.js 16 standalone build"

# Security scan suggestions
docker ai "security improvements for my Dockerfile"

# Multi-stage optimization
docker ai "convert to multi-stage build for smaller image size"
```

## FastAPI Backend Dockerfile Pattern
```dockerfile
# Build stage
FROM python:3.12-slim as builder

WORKDIR /app
COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# Runtime stage
FROM python:3.12-slim

WORKDIR /app
COPY --from=builder /root/.local /root/.local
COPY . .

ENV PATH=/root/.local/bin:$PATH
ENV PYTHONUNBUFFERED=1

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

## Next.js Frontend Dockerfile Pattern
```dockerfile
# Dependencies stage
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

# Build stage
FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run build

# Runtime stage
FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

EXPOSE 3000
CMD ["node", "server.js"]
```

## Environment Variables Best Practices
```dockerfile
# NEVER do this
ENV GEMINI_API_KEY=AIzaSy...  # BAD: Hardcoded secret

# CORRECT: Pass at runtime
# docker run -e GEMINI_API_KEY=$GEMINI_API_KEY myimage

# Use .dockerignore
# .env
# .env.local
# *.pem
```

## Docker Compose for Local Development
```yaml
version: '3.8'
services:
  backend:
    build: ./backend
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - GEMINI_API_KEY=${GEMINI_API_KEY}
      - BETTER_AUTH_SECRET=${BETTER_AUTH_SECRET}
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  frontend:
    build: ./frontend
    ports:
      - "3000:3000"
    environment:
      - NEXT_PUBLIC_API_URL=http://backend:8000
    depends_on:
      backend:
        condition: service_healthy
```

## Quick Practice Tips
1. Enable Gordon in Docker Desktop settings
2. Run `docker ai suggest best Dockerfile for FastAPI app`
3. Analyze and refine the generated Dockerfile
4. Test with `docker build -t myapp .`
5. Validate image size with `docker images`

## Phase IV Relevance
- **Step 1**: Containerize FastAPI backend with Gemini integration
- **Step 2**: Containerize Next.js frontend with standalone output
- **Step 3**: Create docker-compose.yml for local orchestration
- **Step 4**: Prepare for Kubernetes deployment (Helm charts)

## Best Practices
- Use `.dockerignore` to exclude unnecessary files
- Order Dockerfile instructions from least to most frequently changed
- Pin specific base image versions (avoid `latest` tag)
- Use non-root users for security
- Implement proper health checks
- Keep images minimal (Alpine base where possible)
- Never commit secrets to Dockerfiles or docker-compose files
- Use build arguments for build-time configuration only
