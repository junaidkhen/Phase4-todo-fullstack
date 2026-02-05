# AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)

## Overview
Diagnosing and resolving Kubernetes pod errors using AI-powered tools like kubectl-ai and kagent. This skill covers identifying common failure states (CrashLoopBackOff, ImagePullBackOff, Pending), analyzing logs/events, and generating fixes through natural language commands.

## Key Features
- **Natural Language Diagnosis**: Ask questions in plain English/Urdu
- **kubectl-ai Integration**: AI-powered kubectl commands and explanations
- **kagent Cluster Analysis**: Automated cluster-wide issue detection
- **Root Cause Analysis**: Fast identification of failure reasons
- **Fix Generation**: AI-suggested remediation steps

## Common Pod Failure States

| State | Meaning | Common Causes |
|-------|---------|---------------|
| CrashLoopBackOff | Container crashes repeatedly | App error, missing env vars, wrong command |
| ImagePullBackOff | Cannot pull container image | Wrong tag, private registry, no credentials |
| Pending | Pod cannot be scheduled | Insufficient resources, node selector mismatch |
| OOMKilled | Out of memory | Memory limit too low, memory leak |
| CreateContainerError | Container creation failed | Missing secrets, volume mount issues |

## kubectl-ai Commands
```bash
# Diagnose failing pod
kubectl-ai "why is my pod failing?"

# Explain specific error
kubectl-ai "explain why pod is in ImagePullBackOff"

# Get fix suggestions
kubectl-ai "how to fix CrashLoopBackOff for todo-backend pod"

# Analyze resource issues
kubectl-ai "why is my pod stuck in Pending state?"

# Check logs interpretation
kubectl-ai "analyze logs for todo-backend pod and find errors"

# Resource recommendations
kubectl-ai "suggest resource limits for my FastAPI application"
```

## kagent Commands
```bash
# Full cluster diagnosis
kagent "diagnose cluster issues"

# Specific namespace analysis
kagent "check all pods in default namespace"

# Resource utilization
kagent "analyze resource usage across cluster"

# Network issues
kagent "find networking problems in my cluster"

# Security scan
kagent "identify security issues in deployments"
```

## Manual Troubleshooting Commands
```bash
# Check pod status
kubectl get pods -o wide

# Describe pod for events
kubectl describe pod <pod-name>

# View pod logs
kubectl logs <pod-name>
kubectl logs <pod-name> --previous  # crashed container logs

# Check events
kubectl get events --sort-by='.lastTimestamp'

# Resource usage
kubectl top pods
kubectl top nodes

# Check node status
kubectl get nodes
kubectl describe node <node-name>
```

## Troubleshooting Flowchart

```
Pod Not Running?
      │
      ├── Status: Pending
      │   └── Check: Resources, Node Selectors, Taints
      │       └── kubectl describe pod <name> | grep -A5 Events
      │
      ├── Status: ImagePullBackOff
      │   └── Check: Image name, Tag, Registry credentials
      │       └── kubectl describe pod <name> | grep "Failed"
      │
      ├── Status: CrashLoopBackOff
      │   └── Check: Logs, Env vars, Command, Health checks
      │       └── kubectl logs <name> --previous
      │
      ├── Status: CreateContainerError
      │   └── Check: Secrets, ConfigMaps, Volume mounts
      │       └── kubectl describe pod <name>
      │
      └── Status: Running but not working
          └── Check: Service, Ingress, Network policies
              └── kubectl exec -it <name> -- curl localhost:8000/health
```

## Common Fixes

### CrashLoopBackOff
```bash
# Check logs for error
kubectl logs <pod-name> --previous

# Common fixes:
# 1. Missing environment variable
kubectl set env deployment/<name> DATABASE_URL=$DATABASE_URL

# 2. Wrong command
kubectl patch deployment <name> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container>","command":["uvicorn","main:app"]}]}}}}'

# 3. Health check failing
kubectl patch deployment <name> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container>","livenessProbe":{"initialDelaySeconds":60}}]}}}}'
```

### ImagePullBackOff
```bash
# Check image name
kubectl describe pod <name> | grep Image

# Common fixes:
# 1. Wrong tag - update deployment
kubectl set image deployment/<name> <container>=<image>:<correct-tag>

# 2. Private registry - add secret
kubectl create secret docker-registry regcred \
  --docker-server=<registry> \
  --docker-username=<user> \
  --docker-password=<pass>
```

### Pending State
```bash
# Check why pending
kubectl describe pod <name> | grep -A10 Events

# Common fixes:
# 1. Insufficient resources - reduce requests
kubectl patch deployment <name> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container>","resources":{"requests":{"memory":"128Mi","cpu":"100m"}}}]}}}}'

# 2. Node selector mismatch
kubectl label node <node-name> <label-key>=<label-value>
```

### OOMKilled
```bash
# Check memory usage
kubectl top pod <name>

# Fix: Increase memory limit
kubectl patch deployment <name> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container>","resources":{"limits":{"memory":"1Gi"}}}]}}}}'
```

## Quick Practice Exercise
```bash
# 1. Start Minikube
minikube start

# 2. Deploy with intentionally wrong image tag
kubectl create deployment test --image=nginx:wrongtag

# 3. Watch pod status
kubectl get pods -w

# 4. Use AI to diagnose
kubectl-ai "explain why pod is in ImagePullBackOff"

# 5. Or use kagent
kagent "diagnose cluster issues"

# 6. Fix the issue
kubectl set image deployment/test nginx=nginx:latest

# 7. Verify fix
kubectl get pods
```

## Todo Chatbot Specific Troubleshooting

### Backend Pod Issues
```bash
# Missing GEMINI_API_KEY
kubectl-ai "todo-backend pod crashing, check environment variables"

# Database connection failed
kubectl-ai "analyze todo-backend logs for database connection errors"

# Health check failing
kubectl-ai "why is todo-backend readiness probe failing"
```

### Frontend Pod Issues
```bash
# API connection issues
kubectl-ai "todo-frontend cannot connect to backend service"

# Build failures
kubectl-ai "analyze todo-frontend container startup errors"
```

## Phase IV Relevance
- **Step 1**: Deploy to Minikube, expect initial failures
- **Step 2**: Use kubectl-ai to diagnose issues
- **Step 3**: Apply AI-suggested fixes
- **Step 4**: Validate with health checks
- **Step 5**: Document common issues for team

## Best Practices
- Always check events first: `kubectl describe pod <name>`
- Use `--previous` flag for crashed container logs
- Start with AI diagnosis, then verify manually
- Keep resource requests/limits realistic for Minikube
- Use namespaces to isolate troubleshooting
- Save common fixes as scripts or Helm values
- Monitor with `kubectl get pods -w` during deployments
