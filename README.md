# Cloud-Native 5G Observability Hub

## Project Overview

A portfolio-grade, cloud-native platform that deploys an open-source 5G core on both local and cloud Kubernetes clusters, integrating modern observability tools (Prometheus, Grafana, Alertmanager) to collect, visualize, and alert on network KPIs, alarms, and events.

**Goal:** Demonstrate full-stack cloud-native infrastructure skills including Kubernetes, containers, IaC, observability, security, and multi-cluster operations in a real-world telco scenario.

## What This Project Demonstrates

- **Kubernetes & Container Orchestration:** Local and cloud-native deployments
- **Cloud Infrastructure:** EKS/AKS/GKE provisioning via Terraform
- **Observability & Monitoring:** Prometheus metrics collection, Grafana dashboards, Alertmanager routing
- **Network Service Integration:** 5G core platform deployment and metrics exposure
- **Multi-cluster Operations:** Prometheus federation, unified observability across clusters
- **Security & Isolation:** RBAC, network policies, secrets management
- **Infrastructure as Code:** Terraform, Kubernetes manifests, Helm charts
- **CI/CD & Automation:** Deployment automation, configuration management

## Project Structure

```
cloud-native-5g-observability/
├── README.md                          # This file
├── docs/                              # Documentation
│   ├── 5gc-selection.md              # 5G core choice rationale
│   ├── architecture.md               # System architecture
│   ├── deployment.md                 # Deployment guides (local + cloud)
│   ├── observability-setup.md        # Observability pipeline
│   ├── multi-cluster-setup.md        # Multi-cluster configuration
│   ├── runbook-local.md              # Operational procedures
│   ├── troubleshooting.md            # Common issues and fixes
│   └── portfolio-summary.md          # Skills and outcomes
├── infra/                             # Infrastructure as Code
│   ├── k8s/                          # Kubernetes manifests
│   │   ├── namespaces.yaml
│   │   ├── network-policies.yaml
│   │   ├── local/
│   │   ├── cloud/
│   │   └── shared/
│   ├── helm/                         # Helm charts
│   └── terraform/                    # Terraform IaC
├── core/                              # 5G Core & Simulator
│   ├── 5gc/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── config/
│   └── simulator/
│       ├── deployment.yaml
│       └── config/
├── observability/                     # Observability Stack
│   ├── prometheus/
│   │   ├── deployment.yaml
│   │   ├── configmap.yaml
│   │   ├── service.yaml
│   │   ├── alert-rules.yaml
│   │   └── scrape-configs/
│   ├── grafana/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── datasources.yaml
│   │   └── dashboards/
│   ├── alertmanager/
│   │   ├── deployment.yaml
│   │   ├── configmap.yaml
│   │   └── service.yaml
│   └── loki/                         # Phase 2
├── scripts/                           # Automation scripts
│   ├── setup-local-k8s.sh
│   ├── deploy-core.sh
│   ├── deploy-observability.sh
│   ├── deploy-cloud-k8s.sh
│   └── cleanup.sh
├── tests/                             # Testing
│   ├── integration/
│   └── e2e/
└── .github/                           # CI/CD
    └── workflows/
```

## Tech Stack

| Layer | Component | Technology |
|-------|-----------|------------|
| **Orchestration** | Container Runtime | Docker |
| | Kubernetes | kind / k3d / minikube (local), EKS/AKS/GKE (cloud) |
| | Package Manager | Helm / Kustomize |
| **Core Network** | 5G Core | free5GC or Open5GS |
| | SIM Simulator | UERANSIM or built-in |
| **Observability** | Metrics | Prometheus |
| | Visualization | Grafana |
| | Alerting | Alertmanager |
| | Logs (Phase 2) | Loki |
| **Infrastructure** | IaC | Terraform / Helm |
| **CI/CD** | Version Control | Git (GitHub) |
| | CI/CD Pipeline | GitHub Actions (Phase 2) |

## Quick Start

### Prerequisites

- Docker
- kubectl (Kubernetes CLI)
- Terraform (for cloud deployment)
- Git
- A code editor (VS Code recommended)

### Local Deployment (MVP)

1. **Set up local Kubernetes cluster:**
   ```bash
   ./scripts/setup-local-k8s.sh
   ```

2. **Deploy 5G core and simulator:**
   ```bash
   ./scripts/deploy-core.sh
   ```

3. **Deploy observability stack:**
   ```bash
   ./scripts/deploy-observability.sh
   ```

4. **Access UIs:**
   - Prometheus: `kubectl port-forward -n observability svc/prometheus-svc 9090:9090` → http://localhost:9090
   - Grafana: `kubectl port-forward -n observability svc/grafana-svc 3000:3000` → http://localhost:3000 (admin/admin)
   - Alertmanager: `kubectl port-forward -n observability svc/alertmanager-svc 9093:9093` → http://localhost:9093

For detailed setup instructions, see [docs/deployment.md](docs/deployment.md).

## Implementation Phases

### Phase 1: MVP - Local Kubernetes (Current)
- [x] Project structure and planning
- [ ] Choose 5G core repo (Step 1)
- [ ] Set up local Kubernetes (Step 2)
- [ ] Deploy 5G core and simulator (Steps 5–6)
- [ ] Deploy observability stack (Steps 8–13)
- [ ] Verify end-to-end flow (Step 14)
- [ ] Documentation (Step 15)

### Phase 2: Cloud Deployment
- [ ] Provision cloud Kubernetes with Terraform (Step 16)
- [ ] Deploy to cloud cluster (Step 17)
- [ ] Multi-cluster observability via federation (Step 18)

### Phase 3: Production Enhancements
- [ ] Log aggregation (Loki)
- [ ] Distributed tracing (Tempo/Jaeger)
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Advanced security and RBAC
- [ ] Cost optimization

## Architecture Overview

```
┌──────────────────────────────────────────────────┐
│         Kubernetes Cluster (Local/Cloud)         │
│                                                  │
│  ┌─────────────────┐      ┌──────────────────┐ │
│  │  5G Core Pod    │◄─────│ Virtual SIM Pod  │ │
│  └────────┬────────┘      └──────────────────┘ │
│           │ /metrics                            │
│  ┌────────▼───────┐      ┌──────────────────┐ │
│  │ Prometheus Pod │◄─────│  Grafana Pod     │ │
│  └────────┬───────┘      └──────────────────┘ │
│           │ alerts                             │
│  ┌────────▼────────────────────────────────┐  │
│  │    Alertmanager Pod                    │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘
```

For detailed architecture, see [docs/architecture.md](docs/architecture.md).

## Documentation

- [Architecture & Design](docs/architecture.md) — system components and data flow
- [Deployment Guide](docs/deployment.md) — local and cloud setup instructions
- [Observability Setup](docs/observability-setup.md) — Prometheus, Grafana, Alertmanager explained
- [Multi-Cluster Setup](docs/multi-cluster-setup.md) — federation and aggregation
- [Runbook](docs/runbook-local.md) — operational procedures
- [Portfolio Summary](docs/portfolio-summary.md) — skills and outcomes

## Development

### Commit Message Format

```
<type>(<scope>): <subject>

<body>
```

Types: `feat`, `fix`, `docs`, `infra`, `test`, `chore`
Scope: `5gc`, `prometheus`, `grafana`, `k8s`, `cloud`, etc.

Example:
```
feat(5gc): deploy 5G core services to local k8s
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Next Steps

1. Review the implementation plan in [docs/plan.md](docs/plan.md)
2. Start with Step 1: Choose 5G core repository
3. Follow the sequential steps for local MVP deployment
4. Document each step for portfolio value

## Status

**Current Phase:** Discovery & Setup (Phase 1)
**Last Updated:** May 2026

---

**Built for portfolio and real-world telco observability scenarios.**
