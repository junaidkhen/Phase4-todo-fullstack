---
id: "004"
title: "Phase IV Kubernetes Deployment Constitution"
stage: constitution
date: 2026-01-30
surface: agent
model: claude-opus-4-5-20251101
feature: phase4
branch: main
user: junaidkh84
command: /sp.constitution
labels: ["constitution", "phase-iv", "kubernetes", "devops", "minikube"]
links:
  spec: null
  ticket: null
  adr: null
  pr: null
files:
  - specs/phase4/constitution.md
  - .specify/memory/constitution.md
tests: []
---

## Prompt

You are an expert in Spec-Driven Development using Spec-Kit Plus and Claude Code.
You must generate a complete, well-structured Markdown Constitution for Phase IV of the "Evolution of Todo" Hackathon project.

Project Context (from previous phases):
- Phase I: In-memory Python console Todo app (complete)
- Phase II: Full-stack web app with Next.js frontend, FastAPI backend, SQLModel + Neon Serverless PostgreSQL (complete)
- Phase III: AI-powered stateless Todo Chatbot using Gemini API (free tier), google-generativeai SDK, custom function calling tools for add/list/complete/delete/update tasks, custom chat UI (Next.js or similar), all complete and working locally.
- Database: Neon PostgreSQL (external cloud DB, connection via DATABASE_URL)
- Key env vars: GEMINI_API_KEY, DATABASE_URL, any frontend/backend ports

Phase IV Objective:
Deploy the Phase III Todo Chatbot as a cloud-native application on local Kubernetes using Minikube.
Use modern AI-assisted DevOps tools: Docker AI Agent (Gordon), kubectl-ai, kagent, Helm Charts.
Strictly follow Spec-Driven Development: no manual coding, everything generated/refined via Claude Code from specs.

Core Requirements:
- Containerize both backend (FastAPI) and frontend (chat UI) using Docker
- Prefer Docker AI Agent (Gordon) for intelligent Dockerfile generation and operations
- If Gordon unavailable, fall back to standard optimized Dockerfiles
- Create Helm charts for deployment (backend + frontend services, deployments)
- Use kubectl-ai and kagent for AI-assisted Kubernetes commands, troubleshooting, and optimization
- Deploy and verify on local Minikube cluster
- Maintain stateless nature (state in Neon DB)
- Include readiness/liveness probes, resource requests/limits, ConfigMap/Secrets for env vars
- Local testing: access frontend via minikube service or ingress

Important Skills to Emphasize & Demonstrate:
1. AI-Assisted Containerization (Gordon + Dockerfile mastery)
2. Helm Chart Authoring & Templating (with kubectl-ai help)
3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)
4. Local Cluster Management (Minikube resource tuning & addons)
5. Cloud-Native Best Practices & AIOps Mindset (probes, resources, secrets, optimization)

## Response

Created comprehensive Phase IV constitution for Local Kubernetes Deployment:

**Files Created/Modified:**
1. `specs/phase4/constitution.md` - New Phase IV constitution (266 lines)
2. `.specify/memory/constitution.md` - Updated routing document v3.0.0 → v4.0.0

**Constitution Highlights:**

1. **Project Objective**: Deploy Phase III Todo AI Chatbot on local Minikube with AI-assisted DevOps

2. **7 Core Principles**:
   - Spec-Driven Development Only
   - AI-Assisted DevOps First (Gordon, kubectl-ai, kagent)
   - Stateless Container Design
   - Security Through Kubernetes Secrets
   - Resource-Efficient Local Deployment
   - Production-Ready Configuration
   - Iterative Refinement via AI Tools

3. **Architecture**: Text diagram showing Minikube cluster with frontend/backend pods, services, ConfigMaps, Secrets, connecting to external Neon PostgreSQL and Gemini API

4. **Key Deliverables**:
   - Multi-stage Dockerfiles for backend (Python 3.11-slim) and frontend (Node 20-alpine)
   - Helm chart structure with templates for deployments, services, secrets
   - Minikube setup commands
   - AI tools usage examples

5. **5 Skills Demonstrated**:
   - AI-Assisted Containerization
   - Helm Chart Authoring
   - AI-Driven K8s Troubleshooting
   - Local Cluster Management
   - Cloud-Native Best Practices

6. **Success Criteria**: Pods running, probes passing, chat accessible via browser, AI tools documented

## Outcome

SUCCESS - Phase IV constitution created and routing document updated to v4.0.0
