# Step 2: Local Kubernetes Cluster Setup

## Overview

This document describes the local Kubernetes cluster setup for the MVP deployment.

## Cluster Specification

| Component | Specification |
|-----------|---------------|
| **Orchestrator** | k3d (recommended) |
| **Kubernetes Version** | Latest stable (v1.28+) |
| **Nodes** | 1 server + 2 agents minimum |
| **Memory per node** | 4GB minimum |
| **CPU per node** | 2 vCPU minimum |
| **Storage** | Local path provisioner |
| **Networking** | CNI (Flannel, built into k3d) |

## Setup Steps

### 1. Prerequisites

Install the following tools:

- **k3d** (Kubernetes in Docker): https://k3d.io/
  ```bash
  curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
  ```

- **kubectl**: https://kubernetes.io/docs/tasks/tools/
  ```bash
  # On Windows with Chocolatey:
  choco install kubernetes-cli
  ```

- **Docker** (k3d runs on Docker): https://docs.docker.com/get-docker/

### 2. Create Cluster Using Script

Run the setup script:
```bash
chmod +x scripts/setup-local-k8s.sh
./scripts/setup-local-k8s.sh
```

This script:
- Creates a k3d cluster named `5g-observability-local`
- Provisions 1 server node + 2 agent nodes
- Allocates 4GB memory per node
- Installs metrics-server for monitoring
- Creates required namespaces

### 3. Verify Cluster Setup

After script completion, verify:

```bash
# Check nodes
kubectl get nodes

# Check cluster info
kubectl cluster-info

# Check namespaces
kubectl get namespaces

# Should see: 5gc-core, observability, monitoring
```

## Cluster Architecture

```
k3d Cluster: 5g-observability-local
│
├── Server Node (Control Plane)
│   ├── API Server
│   ├── etcd
│   └── Scheduler
│
├── Agent Node 1
│   └── kubelet + kube-proxy
│
└── Agent Node 2
    └── kubelet + kube-proxy

Namespaces:
├── 5gc-core          (5G core services)
├── observability     (Prometheus, Grafana, Alertmanager)
├── monitoring        (exporters, helpers)
└── default           (testing)
```

## Key Features

- **Fast setup:** cluster created in ~2 minutes
- **Low resource overhead:** runs in Docker, suitable for developer machines
- **Production-like:** supports K8s features (namespaces, policies, RBAC)
- **Easy cleanup:** `k3d cluster delete 5g-observability-local`

## Accessing the Cluster

### Local terminal
```bash
kubectl get pods -A
kubectl get svc -A
kubectl logs -n 5gc-core <pod-name>
```

### Port-forwarding to services
```bash
# Prometheus
kubectl port-forward -n observability svc/prometheus-svc 9090:9090

# Grafana
kubectl port-forward -n observability svc/grafana-svc 3000:3000

# Alertmanager
kubectl port-forward -n observability svc/alertmanager-svc 9093:9093
```

## Troubleshooting

### k3d not found
```bash
# Verify installation
which k3d
k3d version
```

### Docker not running
```bash
# Start Docker Desktop or Docker daemon
# On Windows: Start Docker Desktop application
```

### Out of memory errors
Increase Docker Desktop resources:
- Settings → Resources → Memory: allocate 8–12GB

### Nodes not Ready
```bash
# Check node status
kubectl describe node <node-name>

# Check kubelet logs
docker logs k3d-5g-observability-local-server-0
```

## Next Steps

- **Step 3:** Create Kubernetes manifests for 5G core
- **Step 4:** Deploy 5G core and simulator
- **Step 5:** Deploy observability stack

---

**Status:** Ready for 5G Core Deployment
**Last Updated:** May 20, 2026
