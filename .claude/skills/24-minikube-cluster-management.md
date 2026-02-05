# Local Cluster Management (Minikube + Resource Tuning)

## Overview
Managing local Kubernetes clusters with Minikube including driver selection, resource allocation, addon management, and service exposure. This skill ensures your local environment can handle the Todo Chatbot deployment without resource-related crashes.

## Key Features
- **Driver Selection**: Choose optimal driver (docker, hyperkit, virtualbox)
- **Resource Tuning**: Allocate sufficient CPU/RAM for workloads
- **Addon Management**: Enable essential addons (ingress, metrics-server)
- **Service Exposure**: Port-forward and expose services locally
- **Dashboard Access**: Visual cluster management

## Minikube Drivers

| Driver | Platform | Pros | Cons |
|--------|----------|------|------|
| docker | All | Fast, lightweight, no VM | Shared resources with host |
| hyperkit | macOS | Native performance | macOS only |
| hyperv | Windows | Native Hyper-V | Requires Hyper-V enabled |
| virtualbox | All | Cross-platform | Slower, more overhead |
| podman | All | Rootless containers | Less common |

## Starting Minikube

### Recommended for Todo Chatbot (Phase IV)
```bash
# Windows with Docker driver (recommended)
minikube start --driver=docker --cpus=4 --memory=8192 --disk-size=20g

# macOS with Hyperkit
minikube start --driver=hyperkit --cpus=4 --memory=8192

# Linux with Docker
minikube start --driver=docker --cpus=4 --memory=8192

# With specific Kubernetes version
minikube start --driver=docker --cpus=4 --memory=8192 --kubernetes-version=v1.28.0
```

### Minimum Resources for Todo Chatbot
```bash
# Minimum (may have issues)
minikube start --cpus=2 --memory=4096

# Recommended
minikube start --cpus=4 --memory=8192

# Comfortable (if available)
minikube start --cpus=6 --memory=12288
```

## Essential Addons

### Enable Required Addons
```bash
# Ingress controller (required for routing)
minikube addons enable ingress

# Metrics server (required for HPA)
minikube addons enable metrics-server

# Dashboard (optional, for visualization)
minikube addons enable dashboard

# Registry (optional, for local images)
minikube addons enable registry
```

### Check Addon Status
```bash
# List all addons
minikube addons list

# Check specific addon
minikube addons list | grep ingress
```

### Addon Descriptions
| Addon | Purpose | Required for Phase IV |
|-------|---------|----------------------|
| ingress | HTTP routing to services | Yes |
| metrics-server | Resource metrics for HPA | Yes |
| dashboard | Web UI for cluster | Optional |
| registry | Local container registry | Optional |
| storage-provisioner | Dynamic PV provisioning | Auto-enabled |

## Cluster Management Commands

### Lifecycle
```bash
# Start cluster
minikube start

# Stop cluster (preserves state)
minikube stop

# Pause cluster (freeze VMs)
minikube pause

# Unpause cluster
minikube unpause

# Delete cluster (removes everything)
minikube delete

# Delete all clusters
minikube delete --all
```

### Status & Info
```bash
# Cluster status
minikube status

# Cluster IP
minikube ip

# SSH into node
minikube ssh

# View logs
minikube logs

# Check Kubernetes version
minikube kubectl -- version
```

## Service Exposure Methods

### Method 1: minikube service (Recommended)
```bash
# Open service in browser
minikube service todo-backend

# Get URL only
minikube service todo-backend --url

# Specific namespace
minikube service todo-backend -n todo-app
```

### Method 2: Port Forward
```bash
# Forward single service
kubectl port-forward service/todo-backend 8000:8000

# Forward pod directly
kubectl port-forward pod/todo-backend-xxx 8000:8000

# Background port-forward
kubectl port-forward service/todo-backend 8000:8000 &
```

### Method 3: Minikube Tunnel (for LoadBalancer)
```bash
# Start tunnel (requires sudo/admin)
minikube tunnel

# Keep running in separate terminal
# Services with type: LoadBalancer will get external IP
```

### Method 4: NodePort
```bash
# Get NodePort URL
minikube service todo-backend --url

# Access via Minikube IP + NodePort
curl $(minikube ip):30080
```

## Ingress Setup

### Configure /etc/hosts (Windows: C:\Windows\System32\drivers\etc\hosts)
```bash
# Get Minikube IP
minikube ip

# Add to hosts file (example output: 192.168.49.2)
# 192.168.49.2 api.todo.local
# 192.168.49.2 todo.local
```

### Verify Ingress
```bash
# Check ingress controller running
kubectl get pods -n ingress-nginx

# Check ingress resource
kubectl get ingress

# Test ingress
curl -H "Host: api.todo.local" $(minikube ip)/health
```

## Resource Monitoring

### Check Resource Usage
```bash
# Node resources
kubectl top nodes

# Pod resources
kubectl top pods

# All namespaces
kubectl top pods --all-namespaces
```

### Minikube Dashboard
```bash
# Open dashboard in browser
minikube dashboard

# Get dashboard URL only
minikube dashboard --url
```

## Working with Local Images

### Load Local Image to Minikube
```bash
# Build image locally
docker build -t todo-backend:latest ./backend

# Load into Minikube
minikube image load todo-backend:latest

# Or use Minikube's Docker daemon
eval $(minikube docker-env)
docker build -t todo-backend:latest ./backend

# Then use imagePullPolicy: Never in deployment
```

### Verify Image Loaded
```bash
# List images in Minikube
minikube image list | grep todo
```

## Troubleshooting Minikube

### Common Issues

#### "Exiting due to RSRC_INSUFFICIENT_CORES"
```bash
# Reduce CPU request
minikube start --cpus=2

# Or free up host resources
```

#### "no space left on device"
```bash
# Clean up Minikube
minikube delete
minikube start --disk-size=30g

# Or prune Docker
docker system prune -a
```

#### Driver Issues
```bash
# Check available drivers
minikube start --help | grep driver

# Switch driver
minikube delete
minikube start --driver=docker
```

#### Addon Not Working
```bash
# Disable and re-enable
minikube addons disable ingress
minikube addons enable ingress

# Check addon pods
kubectl get pods -n ingress-nginx
```

## Quick Practice Exercise
```bash
# 1. Start with recommended resources
minikube start --cpus=4 --memory=8192

# 2. Enable essential addons
minikube addons enable ingress
minikube addons enable metrics-server

# 3. Open dashboard
minikube dashboard

# 4. Deploy test app
kubectl create deployment nginx --image=nginx
kubectl expose deployment nginx --port=80

# 5. Access service
minikube service nginx --url

# 6. Check resources
kubectl top nodes
kubectl top pods

# 7. Clean up
kubectl delete deployment nginx
kubectl delete service nginx
```

## Phase IV Configuration

### Recommended Setup for Todo Chatbot
```bash
# Start cluster
minikube start \
  --driver=docker \
  --cpus=4 \
  --memory=8192 \
  --disk-size=20g \
  --kubernetes-version=v1.28.0

# Enable addons
minikube addons enable ingress
minikube addons enable metrics-server

# Configure hosts file
echo "$(minikube ip) api.todo.local todo.local" | sudo tee -a /etc/hosts

# Load local images
minikube image load todo-backend:latest
minikube image load todo-frontend:latest

# Verify setup
minikube status
kubectl get nodes
kubectl top nodes
```

## Best Practices
- Always allocate enough resources (4 CPU, 8GB RAM minimum)
- Enable ingress addon before deploying apps with Ingress
- Use `minikube stop` instead of `delete` to preserve state
- Use `eval $(minikube docker-env)` to build images directly in Minikube
- Keep dashboard open for visual monitoring during deployments
- Use `minikube tunnel` in separate terminal for LoadBalancer services
- Configure hosts file for ingress testing
- Clean up unused images with `minikube image rm`
