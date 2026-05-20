# Step 1: 5G Core Repository Selection

## Decision: free5GC vs Open5GS

This document records the 5G core selection decision and rationale for the observability platform.

## Evaluation Criteria

| Criteria | Importance | free5GC | Open5GS |
|----------|-----------|---------|---------|
| **Kubernetes Support** | Critical | Native K8s deployments available | K8s examples available |
| **Metrics Export** | Critical | REST /metrics endpoint (Prometheus) | REST /metrics available |
| **Documentation** | High | Extensive GitHub documentation | Good documentation |
| **Community Activity** | High | Active maintenance, regular updates | Active community |
| **Containerization** | High | Official Docker images | Docker images available |
| **Performance** | Medium | Cloud-native optimized | Production-tested |
| **Learning Curve** | Medium | More complex setup | Simpler, more straightforward |

## Recommendation: Open5GS

### Why Open5GS?

1. **Simpler onboarding** — easier to understand and deploy for learning purposes
2. **Production-proven** — widely deployed in real telco environments
3. **Better Kubernetes examples** — community has more K8s deployment guides
4. **Active maintenance** — regular updates and bug fixes
5. **Clear metrics exposure** — straightforward Prometheus integration

### Key Details

**Repository:** https://github.com/open5gs/open5gs

**Architecture:**
- Core services: `open5gs-amf` (Access & Mobility), `open5gs-smf` (Session), `open5gs-upf` (User Plane)
- Subscriber database: MongoDB (required)
- Metrics: exposed on `/metrics` endpoint (Prometheus format)

**Kubernetes Deployment:**
- Helm charts available: https://github.com/open5gs/open5gs-k8s
- or raw YAML manifests can be created

**Subscriber Simulator:**
- Tool: `ueransim` (separate project)
- Purpose: Simulate mobile subscribers, generate network traffic
- Repository: https://github.com/aligungr/UERANSIM

**Core Metrics Exposed:**
- `open5gs_amf_subscribers_total` — total authenticated subscribers
- `open5gs_smf_sessions_active` — active sessions
- `open5gs_upf_pdr_count` — packet detection rules
- `open5gs_upf_far_count` — forwarding action rules
- Custom metrics for KPIs

## Deployment Model

### Local Kubernetes (MVP)
- k3d (recommended) or minikube
- Open5GS deployed in `5gc-core` namespace
- UERANSIM simulator in same namespace
- 1 MongoDB instance for subscriber database

### Cloud Kubernetes (Phase 2)
- AWS EKS cluster
- Managed MongoDB Atlas (optional) or self-hosted in cluster
- Same Open5GS manifests with cloud-specific adjustments

## Next Steps

1. Create Kubernetes manifests for Open5GS deployment
2. Prepare UERANSIM subscriber simulator configuration
3. Expose metrics endpoint for Prometheus scraping
4. Document 5G core services and ports

---

**Decision Made:** May 20, 2026
**Status:** Ready for Step 2 (Local Kubernetes Setup)
