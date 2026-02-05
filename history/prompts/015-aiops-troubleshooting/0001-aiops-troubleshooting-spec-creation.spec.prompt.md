---
id: "0001"
title: "AIOps Troubleshooting Spec Creation"
stage: spec
date: 2026-01-31
surface: agent
model: claude-opus-4-5-20251101
feature: 015-aiops-troubleshooting
branch: 015-aiops-troubleshooting
user: junaidkh84
command: /sp.specify
labels: ["kubernetes", "aiops", "kubectl-ai", "kagent", "troubleshooting", "phase-iv", "chunk-e"]
links:
  spec: specs/015-aiops-troubleshooting/spec.md
  ticket: null
  adr: null
  pr: null
files:
  - specs/015-aiops-troubleshooting/spec.md
  - specs/015-aiops-troubleshooting/checklists/requirements.md
tests:
  - null
---

## Prompt

```text
chunk-e
You are strictly following the Constitution of Phase-IV

Generate SPEC for "Chunk E: AIOps Troubleshooting & Optimization"

Objective: Use AI tools for debugging and improving deployment.

Key requirements:
- kubectl-ai for diagnostic commands
- kagent for health analysis & suggestions
- Common failure scenarios & fixes

Emphasize skills:
3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)

Use agents:
- kubectl-ai / kagent Style Diagnostic Agent
- AIOps & Optimization Agent

Output:
# Chunk E Spec: AIOps & Troubleshooting

## Example kubectl-ai Prompts

## kagent Usage Examples

## Common Errors & Fixes Table

## Final Verification Checklist
```

## Response snapshot

Created specification for Chunk E: AIOps Troubleshooting & Optimization with:
- 5 prioritized user stories covering pod diagnostics, natural language commands, health analysis, optimization, and error reference
- 12 functional requirements (FR-001 to FR-012) with testable criteria
- 8 measurable success criteria (SC-001 to SC-008)
- kubectl-ai example prompts organized by category (pod diagnostics, resource analysis, networking, configuration)
- kagent usage examples for health analysis, diagnostics, optimization, and troubleshooting workflows
- Common Errors & Fixes table with 10 distinct error types
- Final Verification Checklist covering deployment health, configuration compliance, connectivity, AI tools documentation, and functional verification
- Alignment with Phase IV Constitution Skill 3: AI-Driven Kubernetes Troubleshooting

## Outcome

- Impact: Created complete specification for AI-assisted Kubernetes troubleshooting workflow
- Tests: N/A (specification document, no code)
- Files: 2 files created (spec.md, checklists/requirements.md)
- Next prompts: `/sp.clarify` or `/sp.plan` for implementation planning
- Reflection: Spec provides comprehensive AIOps guidance with practical examples for kubectl-ai and kagent

## Evaluation notes (flywheel)

- Failure modes observed: None - spec completed without clarification markers
- Graders run and results (PASS/FAIL): Quality checklist PASS (all items verified)
- Prompt variant (if applicable): Standard sp.specify workflow
- Next experiment (smallest change to try): Consider adding specific AI model/API requirements for kubectl-ai if relevant
