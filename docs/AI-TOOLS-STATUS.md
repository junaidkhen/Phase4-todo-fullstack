# AI Tools Status Document

**Feature**: AIOps Troubleshooting & Optimization (Chunk E)
**Phase**: IV (Local Kubernetes Deployment)
**Skill Demonstrated**: 3. AI-Driven Kubernetes Troubleshooting (kubectl-ai + kagent)
**Last Updated**: 2026-02-01

## Tool Availability Summary

| Tool | Status | Version | Notes |
|------|--------|---------|-------|
| **kubectl-ai** | Installed | latest | Natural language to kubectl commands |
| **k9s** | Not Installed | - | Interactive TUI alternative to kagent |
| **kagent** | Not Available | - | Using fallback scripts |
| **kubectl** | Installed | v1.28+ | Standard CLI (always available) |

## kubectl-ai Configuration

### Installation Method
```bash
# Installed via Go
go install github.com/sozercan/kubectl-ai@latest
export PATH=$PATH:$(go env GOPATH)/bin
```

### Configuration
```bash
# Required environment variable
export OPENAI_API_KEY="<your-openai-api-key>"

# Add to ~/.bashrc for persistence
echo 'export OPENAI_API_KEY="<your-key>"' >> ~/.bashrc
```

### Verification
```bash
# Check installation
which kubectl-ai
# Output: /usr/local/bin/kubectl-ai

# Test connectivity
kubectl-ai "list all namespaces"
# Expected: Generates kubectl get namespaces
```

## k9s Status

**Status**: Not Installed

### Installation Options (for future use)

**Option A: Homebrew (macOS/Linux)**
```bash
brew install k9s
```

**Option B: WebInstall**
```bash
curl -sS https://webinstall.dev/k9s | bash
```

**Option C: Manual Download**
```bash
# Linux
curl -LO https://github.com/derailed/k9s/releases/latest/download/k9s_Linux_amd64.tar.gz
tar -xzf k9s_Linux_amd64.tar.gz
sudo mv k9s /usr/local/bin/
```

## kagent Alternative

Since kagent is not available, we use custom fallback scripts:

### Available Fallback Scripts

| Script | Location | Purpose |
|--------|----------|---------|
| `health-check.sh` | `scripts/aiops/health-check.sh` | Quick health verification |
| `health-report.sh` | `scripts/aiops/health-report.sh` | Comprehensive health analysis |

### Usage Examples

```bash
# Quick health check
./scripts/aiops/health-check.sh todo-app

# Full health report
./scripts/aiops/health-report.sh todo-app

# Save report to file
./scripts/aiops/health-report.sh todo-app --output docs/screenshots/health-report.txt
```

## Cluster Connectivity

```bash
# Current context
kubectl config current-context
# Expected: minikube

# Cluster info
kubectl cluster-info
# Expected: Kubernetes control plane running at...

# Namespace verification
kubectl get namespace todo-app
# Expected: todo-app Active
```

## Fallback Strategy

When AI tools are unavailable, use these standard kubectl commands:

| AI Tool Query | Fallback Command |
|---------------|------------------|
| "why is pod crashing" | `kubectl logs <pod> --previous -n todo-app` |
| "show pods not running" | `kubectl get pods -n todo-app \| grep -v Running` |
| "check pod health" | `kubectl describe pod <pod> -n todo-app` |
| "get resource usage" | `kubectl top pods -n todo-app` |
| "show recent events" | `kubectl get events -n todo-app --sort-by=.lastTimestamp` |
| "find pods without limits" | `kubectl get pods -o json \| jq '.items[].spec.containers[].resources'` |

## Tool Usage Documentation

All AI tool interactions during this hackathon will be documented in:
- `docs/AI-TOOLS-USAGE-LOG.md` - Detailed command log
- `docs/AIOPS-DEMO.md` - Demonstration script
- `docs/screenshots/` - Visual evidence

## Recommendations

1. **kubectl-ai**: Ready for use - excellent for natural language queries
2. **k9s**: Consider installing for interactive cluster exploration
3. **Fallback scripts**: Use when AI tools are unavailable or for offline scenarios
4. **Documentation**: Capture all AI tool outputs for hackathon demonstration
