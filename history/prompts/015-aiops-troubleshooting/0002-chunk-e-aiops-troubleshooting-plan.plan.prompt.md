---
id: "0002"
title: "Chunk E AIOps Troubleshooting Plan"
stage: plan
date: 2026-01-31
surface: agent
model: claude-opus-4-5-20251101
feature: 015-aiops-troubleshooting
branch: 015-aiops-troubleshooting
user: junaidkh84
command: /sp.plan chunk-e
labels: ["aiops", "kubectl-ai", "kagent", "troubleshooting", "diagnostics", "phase-iv"]
links:
  spec: specs/015-aiops-troubleshooting/spec.md
  ticket: null
  adr: null
  pr: null
files:
  - specs/015-aiops-troubleshooting/plan.md
tests:
  - null
---

## Prompt

chunk-e
You are strictly following the Constitution of Phase IV.

And used approved Chunk E spec.

Generate IMPLEMENTATION PLAN for Chunk E: AIOps Troubleshooting & Optimization.

Focus on skill:
3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)

Use these agents:
- kubectl-ai / kagent Style Diagnostic Agent
- AIOps & Optimization Agent

Plan should cover:
- Installing/configuring kubectl-ai & kagent (if not done)
- Common failure scenarios (CrashLoop, Pending, OOM)
- Diagnostic workflow using natural language commands
- Health check & optimization suggestions
- Final end-to-end verification checklist
- Logging & documentation for README

Output:
# Chunk E Implementation Plan

1. ...

## Response snapshot

Generated comprehensive Chunk E Implementation Plan for AIOps Troubleshooting & Optimization with 5 phases and 13 steps:

**Phase 0: AI Tool Installation & Configuration**
- Install kubectl-ai (Homebrew/Go/Binary options)
- Install kagent or alternatives (k9s, kubectl-doctor)
- Configure API keys (OpenAI/Azure)
- Verify tool connectivity with cluster

**Phase 1: Common Failure Scenarios & Diagnosis**
- Step 4: CrashLoopBackOff - Create failing pod, diagnose with kubectl-ai, document resolution pattern
- Step 5: Pending Pod - Resource constraint scenario, AI diagnosis, resolution pattern
- Step 6: OOMKilled - Memory limit exceeded scenario, AI diagnosis, resolution pattern
- Step 7: ImagePullBackOff - Image pull failure, AI diagnosis, resolution pattern

**Phase 2: Health Analysis & Optimization**
- Step 8: Namespace health analysis with kubectl-ai and k9s
- Health report template script (8-section report)
- Step 9: Optimization suggestions (resource right-sizing, best practices)

**Phase 3: Natural Language Command Generation**
- Step 10: 30+ kubectl-ai example prompts for:
  - Pod operations (list, logs, resource usage)
  - Deployment operations (scale, update, rollback)
  - Networking operations (services, connectivity, DNS)
  - Configuration queries (secrets, limits, probes)

**Phase 4: Final Verification Checklist**
- Step 11: Comprehensive verification (deployment, config, connectivity, functional)
- Step 12: AI tools documentation for hackathon (usage log, screenshots)

**Phase 5: Error Reference Documentation**
- Step 13: Error reference guide with 5+ common errors, symptoms, causes, diagnosis, fixes

**Skill Focused**: AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)

## Outcome

- ✅ Impact: New plan document created at specs/015-aiops-troubleshooting/plan.md with 5 phases, 13 steps
- 🧪 Tests: Verification checklist with 20+ items, intentional failure scenarios for diagnosis practice
- 📁 Files: 1 file created (plan.md)
- 🔁 Next prompts: /sp.tasks to generate implementation tasks, then execute troubleshooting workflows
- 🧠 Reflection: Comprehensive AIOps plan with practical failure scenarios and AI-assisted diagnosis workflows

## Evaluation notes (flywheel)

- Failure modes observed: None - plan created successfully
- Graders run and results (PASS/FAIL): Constitution Check PASS (all 7 principles, emphasis on Principle VII)
- Prompt variant (if applicable): Standard /sp.plan workflow
- Next experiment (smallest change to try): Execute /sp.tasks to generate actionable implementation tasks
