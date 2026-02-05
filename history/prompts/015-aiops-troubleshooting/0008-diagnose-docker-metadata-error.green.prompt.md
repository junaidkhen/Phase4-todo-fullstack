---
id: 0008
title: Diagnose and fix Docker metadata error in Minikube
stage: green
date: 2026-02-05
surface: agent
model: claude-sonnet-4-5-20250929
feature: 015-aiops-troubleshooting
branch: 015-aiops-troubleshooting
user: junaidkh84
command: diagnose docker build metadata error after eval $(minikube docker-env)
labels: ["docker","minikube","credsStore","buildx","wsl2","troubleshooting"]
links:
  spec: specs/015-aiops-troubleshooting/
  ticket: null
  adr: null
  pr: null
files:
 - /home/junaidkh84/.docker/config.json (modified: removed credsStore desktop.exe)
 - /mnt/e/Junaid/Hackathon-II/Phase-IV/todo-fullstack/backend/Dockerfile (modified: fixed python3.11 -> python3.12 in PYTHONPATH)
tests:
 - docker build todo-backend:local -- PASS
 - docker build todo-frontend:local -- PASS
 - docker pull python:3.12-slim inside minikube -- PASS
 - minikube ssh nslookup registry-1.docker.io -- PASS
 - minikube ssh curl registry-1.docker.io -- PASS (HTTP 401 expected for unauthenticated /v2/)
---

## Prompt

The user reported: ERROR [internal] load metadata for docker.io/library/python:3.12-slim
after running eval $(minikube docker-env). Requested systematic diagnosis across minikube status,
docker info, outbound connectivity, and DNS resolution, followed by a fix.

## Response snapshot

Root cause: ~/.docker/config.json contained "credsStore": "desktop.exe" -- a Windows credential
helper binary. After eval $(minikube docker-env) points DOCKER_HOST at the Linux daemon inside
Minikube, buildx attempts to fork docker-credential-desktop.exe to authenticate the registry
metadata request. Linux cannot exec a PE binary, producing "exec format error" which surfaces as
the generic "load metadata" failure.

Secondary issue found: backend/Dockerfile line 37 referenced python3.11 in PYTHONPATH but the
FROM image is python:3.12-slim.

Fix applied:
1. Removed credsStore from ~/.docker/config.json (Docker Hub public images need no credentials)
2. Corrected PYTHONPATH from python3.11 to python3.12 in backend/Dockerfile line 37

Both images (todo-backend:local 365MB, todo-frontend:local 207MB) built and tagged successfully
in the Minikube daemon.

## Outcome

- Impact: Unblocked all Docker image builds inside Minikube for the remainder of the deployment pipeline.
- Tests: Both multi-stage builds completed end-to-end with zero errors. All pip and npm dependencies resolved.
- Files: config.json (host), backend/Dockerfile (repo)
- Next prompts: helm install / kubectl apply to deploy the images; verify pods reach Running state.
- Reflection: The error message "load metadata" is a high-level buildx wrapper around the actual credential helper exec failure. Always check config.json credsStore when WSL2 + Minikube + Docker Desktop are in play.

## Evaluation notes (flywheel)

- Failure modes observed: credsStore pointing to Windows .exe binary; transient PyPI resolution failure (resolved on retry); ghost desktop-linux buildx builder that cannot be removed via API
- Graders run and results (PASS/FAIL): docker build backend PASS, docker build frontend PASS
- Prompt variant (if applicable): N/A
- Next experiment (smallest change to try): Add a post-minikube-docker-env wrapper script that strips credsStore automatically before any build
