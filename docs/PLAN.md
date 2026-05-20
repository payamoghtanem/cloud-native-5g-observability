# Implementation Plan: Cloud-Native 5G Observability Hub

## Overview

This is the master plan document for implementing a cloud-native 5G observability platform on Kubernetes with Prometheus and Grafana. The plan is organized into 7 phases with clear, sequential steps, dependencies, and acceptance criteria.

**Total Estimated Time:** 14–21 hours  
**Current Status:** Phase 1 (Setup) - IN PROGRESS  
**Last Updated:** May 20, 2026

---

## Phase 1: Discovery & Setup

### ✅ Step 1: Choose 5G Core Repository
- **Status:** COMPLETED
- **Decision:** Open5GS (vs free5GC)
- **Rationale:** Simpler onboarding, production-proven, better K8s examples
- **Output:** `docs/5gc-selection.md`

### ✅ Step 2: Set up Local Kubernetes Cluster
- **Status:** READY
- **Tool:** k3d (recommended)
- **Spec:** 1 server + 2 agents, 4GB RAM per node
- **Script:** `scripts/setup-local-k8s.sh`
- **Output:** Local cluster `5g-observability-local`

### ✅ Step 3: Create Repo Structure & Initialize Git
- **Status:** COMPLETED
- **Action:** Scaffolded directory structure
- **Output:** Git repository with folders: docs/, infra/, core/, observability/, scripts/
- **First Commit:** `initial: scaffold project structure`

### ✅ Step 4: Create Kubernetes Namespaces & Network Policies
- **Status:** COMPLETED
- **Namespaces:** `5gc-core`, `observability`, `monitoring`
- **Policies:** Default deny, allow scraping, isolated communication
- **Output:** `infra/k8s/namespaces.yaml`, `infra/k8s/network-policies.yaml`

---

## Phase 2: Deploy 5G Core & Virtual SIM

### → Step 5: Deploy 5G Core to Local Kubernetes
- **Status:** READY TO DEPLOY
- **Component:** Open5GS (AMF, SMF, UPF, NRF, NSSF)
- **Namespace:** `5gc-core`
- **Manifest:** `core/5gc/deployment.yaml`
- **Acceptance:**
  - [ ] All core pods Running and Ready
  - [ ] Service `5gc-core-svc` has valid ClusterIP
  - [ ] Metrics endpoint accessible on port 8080
  - [ ] Logs show no critical errors
- **Execution:** `kubectl apply -f core/5gc/deployment.yaml`

### → Step 6: Deploy MongoDB (5G Subscriber Database)
- **Status:** READY TO DEPLOY
- **Purpose:** Store subscriber credentials and profiles
- **Namespace:** `5gc-core`
- **Manifest:** `core/5gc/mongodb.yaml`
- **Initial data:** 2 test subscribers loaded
- **Acceptance:**
  - [ ] MongoDB pod Running
  - [ ] Service endpoint accessible
  - [ ] Test subscribers present in DB

### → Step 7: Deploy UERANSIM Simulator
- **Status:** READY TO DEPLOY
- **Component:** UERANSIM (subscriber simulator)
- **Namespace:** `5gc-core`
- **Manifest:** `core/simulator/deployment.yaml`
- **Config:** 5 simulated subscribers
- **Acceptance:**
  - [ ] Simulator pod Running
  - [ ] Logs show successful connection to 5G core
  - [ ] Core logs show subscriber authentications
  - [ ] Network traffic being generated

### → Step 8: Verify 5G Core Metrics Endpoint
- **Status:** READY TO VERIFY
- **Action:** Test metrics exposed on `/metrics`
- **Command:** `kubectl port-forward -n 5gc-core svc/5gc-core-svc 8080:8080; curl http://localhost:8080/metrics`
- **Acceptance:**
  - [ ] HTTP 200 response
  - [ ] Prometheus format text returned
  - [ ] 5+ core metrics identified
  - [ ] Metrics have meaningful values

---

## Phase 3: Deploy Observability Stack

### → Step 9: Deploy Prometheus
- **Status:** READY TO DEPLOY
- **Namespace:** `observability`
- **Manifests:** 
  - `observability/prometheus/configmap.yaml` (config + alert rules)
  - `observability/prometheus/deployment.yaml` (pod definition)
- **Config:**
  - Scrape interval: 15 seconds
  - Retention: 24 hours
  - Storage: emptyDir (local for MVP)
- **Acceptance:**
  - [ ] Pod Running and Ready
  - [ ] UI accessible on port 9090
  - [ ] Self-monitoring target UP

### → Step 10: Configure Prometheus Scraping of 5G Core
- **Status:** READY TO CONFIGURE
- **Action:** Update ConfigMap with scrape target for 5G core
- **Target:** `5gc-core-svc.5gc-core.svc.cluster.local:8080`
- **Labels:** cluster=local, environment=local
- **Verification:** Prometheus UI → Status → Targets
- **Acceptance:**
  - [ ] 5gc-core target shows "UP"
  - [ ] Metrics being ingested (check with query `open5gs_amf_subscribers_total`)
  - [ ] No scrape errors in logs

### → Step 11: Deploy Grafana
- **Status:** READY TO DEPLOY
- **Namespace:** `observability`
- **Manifest:** `observability/grafana/deployment.yaml`
- **Config:**
  - Default credentials: admin/admin
  - Datasource: Prometheus (auto-configured)
- **Acceptance:**
  - [ ] Pod Running and Ready
  - [ ] UI accessible on port 3000
  - [ ] Prometheus datasource shows "Data source is working"

### → Step 12: Build Grafana Dashboard for 5G KPIs
- **Status:** READY (MANUAL)
- **Dashboard Name:** "5G Core KPIs"
- **Panels (minimum 5):**
  - Subscriber Count (gauge, query: `open5gs_amf_subscribers_total`)
  - Active Sessions (time-series, query: `open5gs_smf_sessions_active`)
  - Data Throughput (graph, query: `open5gs_upf_throughput_bytes_per_sec`)
  - Auth Success Rate (percentage, query: success/attempts)
  - Latency (histogram)
- **Export:** Save JSON to `observability/grafana/dashboards/5g-core-kpis.json`
- **Acceptance:**
  - [ ] Dashboard displays all 5 panels
  - [ ] All panels show real data from Prometheus
  - [ ] No "no data" or error messages
  - [ ] JSON file saved and committed

---

## Phase 4: Alerting Setup

### → Step 13: Define Alert Rules in Prometheus
- **Status:** READY
- **File:** `observability/prometheus/alert-rules.yaml`
- **Alerts Defined (5):**
  1. `HighSubscriberCount` — subscribers > 100 for 5+ min (warning)
  2. `LowDataThroughput` — throughput < 100 Mbps (warning)
  3. `HighAuthFailureRate` — auth failures > 10% (critical)
  4. `PrometheusScrapeFailed` — 5G core endpoint unreachable (critical)
  5. `AlertmanagerDown` — Alertmanager not responding (critical)
- **Acceptance:**
  - [ ] All 5 alert rules valid YAML
  - [ ] Prometheus loads rules without errors
  - [ ] Alert rules visible in Prometheus UI → Alerts
  - [ ] Can manually trigger at least one alert

### → Step 14: Deploy Alertmanager
- **Status:** READY TO DEPLOY
- **Namespace:** `observability`
- **Manifest:** `observability/alertmanager/deployment.yaml`
- **Config:**
  - Resolve timeout: 5 minutes
  - Grouping: by alertname, cluster, severity
  - Receivers: default (placeholder for Phase 2 Slack/email)
- **Integration:** Prometheus configured to send alerts to Alertmanager
- **Acceptance:**
  - [ ] Pod Running and Ready
  - [ ] UI accessible on port 9093
  - [ ] Prometheus successfully sends alerts (check Prometheus logs)
  - [ ] Manual alert test fires and appears in Alertmanager UI

---

## Phase 5: End-to-End Verification

### → Step 15: Verify Complete Local Observability Pipeline
- **Status:** READY
- **Checklist:**
  - [ ] All pods Running/Ready: `kubectl get pods -A`
  - [ ] All services have valid ClusterIP: `kubectl get svc -A`
  - [ ] Prometheus targets UP: `http://localhost:9090/targets` (via port-forward)
  - [ ] Prometheus queries return data: query `subscriber_count`
  - [ ] Grafana dashboard displays KPIs: `http://localhost:3000` (admin/admin)
  - [ ] Alertmanager receives alerts: manually trigger alert, check UI
  - [ ] Alert test passes
  - [ ] No crash loops: `kubectl describe pod <pod-name>`
- **Output:** Verification report in `docs/verification-local-mvp.md`

### → Step 16: Document Local Deployment & Create Runbook
- **Status:** READY
- **Documents:**
  - `docs/deployment.md` — complete setup guide (local + cloud sections)
  - `docs/observability-setup.md` — how Prometheus/Grafana/Alertmanager work
  - `docs/runbook-local.md` — operational procedures and troubleshooting
- **Updates:**
  - Main `README.md` with quick-start and architecture overview
  - Architecture diagram in `docs/architecture.md`
- **Acceptance:**
  - [ ] All docs complete and professional
  - [ ] Clear enough for external reproduction
  - [ ] No typos or formatting issues
  - [ ] Links work and reference correct files

---

## Phase 6: Cloud Deployment & Multi-Cluster

### → Step 17: Provision Cloud Kubernetes (EKS)
- **Status:** READY (Phase 2)
- **Tool:** Terraform
- **Files:**
  - `infra/terraform/provider.tf` — AWS provider
  - `infra/terraform/eks.tf` — EKS cluster
  - `infra/terraform/vpc.tf` — networking
- **Spec:**
  - Cluster name: `5g-observability-cloud`
  - Region: us-east-1
  - 2–3 worker nodes (t3.medium)
  - Auto-scaling: min 2, max 5
- **Execution:**
  ```bash
  cd infra/terraform
  terraform init
  terraform plan
  terraform apply
  aws eks update-kubeconfig --name 5g-observability-cloud --region us-east-1
  ```
- **Acceptance:**
  - [ ] Terraform code valid
  - [ ] Cluster created and nodes Ready
  - [ ] kubeconfig updated
  - [ ] `kubectl get nodes` shows cloud nodes

### → Step 18: Deploy to Cloud Cluster
- **Status:** READY (Phase 2)
- **Action:** Apply same manifests to cloud cluster
  ```bash
  kubectl create namespace 5gc-core
  kubectl create namespace observability
  kubectl apply -f core/5gc/ -n 5gc-core
  kubectl apply -f core/simulator/ -n 5gc-core
  kubectl apply -f observability/ -n observability
  ```
- **Acceptance:**
  - [ ] All pods Running in cloud cluster
  - [ ] Prometheus scraping cloud 5G core
  - [ ] Grafana dashboard shows cloud KPIs

### → Step 19: Enable Multi-Cluster Observability (Federation)
- **Status:** READY (Phase 2)
- **Approach:** Prometheus Federation
  - Local Prometheus acts as aggregator
  - Local Prometheus scrapes cloud Prometheus `/federate` endpoint
  - Metrics labeled with cluster name
- **Implementation:**
  ```yaml
  scrape_configs:
    - job_name: 'federated-cloud'
      honor_labels: true
      metrics_path: '/federate'
      params:
        'match[]':
          - '{job="5gc-core"}'
      static_configs:
        - targets: ['<cloud-prometheus-url>:9090']
      relabel_configs:
        - source_labels: [__address__]
          target_label: cluster
          replacement: 'cloud'
  ```
- **Unified Dashboard:** Queries with `cluster` label
  - `open5gs_amf_subscribers_total{cluster="local"}`
  - `open5gs_amf_subscribers_total{cluster="cloud"}`
  - `sum(open5gs_amf_subscribers_total)` (total across clusters)
- **Documentation:** `docs/multi-cluster-setup.md`
- **Acceptance:**
  - [ ] Federated scrape job created
  - [ ] Prometheus shows federated target UP
  - [ ] Multi-cluster queries return correct data
  - [ ] Unified Grafana dashboard created and displays both clusters
  - [ ] Alerts fire correctly across clusters

---

## Phase 7: Portfolio Documentation & Finalization

### → Step 20: Create Comprehensive Documentation
- **Status:** READY (Phase 2)
- **Documents:**
  - `docs/architecture.md` — expanded with full component details, diagrams, decisions
  - `docs/deployment.md` — complete setup guides (local + cloud)
  - `docs/observability-setup.md` — Prometheus/Grafana/Alertmanager explained
  - `docs/multi-cluster-setup.md` — federation architecture and setup
  - `docs/lessons-learned.md` — challenges, solutions, best practices
  - `docs/runbook-local.md` — operational procedures
  - `README.md` — polished project overview
- **Quality:**
  - Professional language and formatting
  - Clear explanations with examples
  - Links between documents
  - No typos or errors

### → Step 21: Prepare Portfolio Summary & Demo
- **Status:** READY (Phase 2)
- **Documents:**
  - `docs/portfolio-summary.md` — skills demonstrated, outcomes, challenges
  - `docs/demo-script.md` — 10–15 min walkthrough from setup to dashboards
- **Code Cleanup:**
  - Remove commented code
  - Consistent formatting
  - Clear variable names
  - Comments explain *why*, not *what*
- **Git Hygiene:**
  - Follow commit format: `<type>(<scope>): <subject>`
  - Clean commit history
  - Meaningful commit messages
- **Release:**
  - Tag: `git tag -a v1.0.0-mvp -m "MVP: local + cloud 5G observability"`
  - Ready for portfolio review

---

## File Structure

```
cloud-native-5g-observability/
├── README.md ✅
├── .gitignore ✅
├── docs/ ✅
│   ├── 5gc-selection.md ✅
│   ├── architecture.md ✅
│   ├── deployment.md (WIP - deployment-local-setup.md done)
│   ├── observability-setup.md ✅
│   ├── multi-cluster-setup.md (Phase 2)
│   ├── runbook-local.md (Step 16)
│   ├── verification-local-mvp.md (Step 15)
│   ├── portfolio-summary.md (Phase 2)
│   └── demo-script.md (Phase 2)
├── infra/ ✅
│   ├── k8s/
│   │   ├── namespaces.yaml ✅
│   │   ├── network-policies.yaml ✅
│   │   ├── local/ (reserved)
│   │   ├── cloud/ (Phase 2)
│   │   └── shared/ (reserved)
│   ├── helm/ (Phase 2)
│   └── terraform/ (Phase 2)
├── core/ ✅
│   ├── 5gc/
│   │   ├── deployment.yaml ✅
│   │   └── mongodb.yaml ✅
│   └── simulator/
│       └── deployment.yaml ✅
├── observability/ ✅
│   ├── prometheus/
│   │   ├── deployment.yaml ✅
│   │   ├── configmap.yaml ✅
│   │   ├── alert-rules.yaml ✅
│   │   └── service (in deployment.yaml)
│   ├── grafana/
│   │   ├── deployment.yaml ✅
│   │   ├── datasources.yaml (in deployment.yaml)
│   │   ├── dashboards/
│   │   │   └── 5g-core-kpis.json (Step 12)
│   │   └── service (in deployment.yaml)
│   ├── alertmanager/
│   │   ├── deployment.yaml ✅
│   │   └── service (in deployment.yaml)
│   └── loki/ (Phase 2)
├── scripts/ ✅
│   ├── setup-local-k8s.sh ✅
│   ├── deploy-core.sh ✅
│   ├── deploy-observability.sh ✅
│   ├── deploy-cloud-k8s.sh (Phase 2)
│   └── cleanup.sh (reserved)
├── tests/ (Phase 2)
│   ├── integration/
│   └── e2e/
└── .github/ (Phase 2)
    └── workflows/
```

---

## Execution Roadmap

### Phase 1: ✅ COMPLETE
1. ✅ Chose Open5GS
2. ✅ Created repo structure
3. ✅ Initialized Git
4. ✅ Created K8s manifests
5. ✅ Drafted documentation

### Phase 2: → NEXT (Ready to Deploy)
1. → Deploy local K8s cluster (`scripts/setup-local-k8s.sh`)
2. → Deploy 5G core (`kubectl apply -f core/`)
3. → Deploy observability stack (`kubectl apply -f observability/`)
4. → Verify end-to-end flow
5. → Document and commit

### Phase 3: (Phase 2 - Cloud)
1. Cloud K8s provisioning with Terraform
2. Deploy to cloud
3. Multi-cluster federation
4. Unified dashboards

### Phase 4: (Phase 3 - Polish)
1. Logs aggregation (Loki)
2. Distributed tracing (Tempo)
3. CI/CD automation
4. Advanced security

---

## Next Immediate Actions

### For Next Session:

1. **Open workspace in VS Code:**
   ```bash
   code C:\Users\Parasto\projects\cloud-native-5g-observability
   ```

2. **Execute Phase 2 deployment:**
   - Verify k3d is installed
   - Run `./scripts/setup-local-k8s.sh`
   - Run `./scripts/deploy-core.sh`
   - Run `./scripts/deploy-observability.sh`

3. **Verify end-to-end flow:**
   - Prometheus targets UP
   - Grafana dashboard shows data
   - Alertmanager receives alerts

4. **Document observations:**
   - Create `docs/verification-local-mvp.md`
   - Create `docs/runbook-local.md`

---

## Key Decisions & Rationale

| Decision | Choice | Why |
|----------|--------|-----|
| **5G Core** | Open5GS | Simpler, production-proven, better K8s docs |
| **Local K8s** | k3d | Fast, lightweight, resource-efficient |
| **Metrics Store** | Prometheus | Industry standard, powerful queries, federation |
| **Dashboard** | Grafana | Rich visualization, widely adopted, free |
| **Alerting** | Alertmanager | Prometheus-native, powerful routing |
| **IaC** | Terraform | Standard cloud provisioning tool |
| **Multi-Cluster** | Federation | Simpler than Cortex/Thanos for MVP |

---

## Success Criteria

### MVP Complete When:
- ✅ Local cluster with 5G core, simulator, Prometheus, Grafana, Alertmanager all running
- ✅ Prometheus scraping 5G core metrics (target UP)
- ✅ Grafana dashboard displays 5+ KPIs with real data
- ✅ Alert rules firing and routed to Alertmanager
- ✅ Complete documentation and runbook
- ✅ Clean Git history with meaningful commits
- ✅ Ready for portfolio review

### Project Complete When:
- ✅ Everything above +
- ✅ Cloud Kubernetes cluster provisioned
- ✅ Multi-cluster observability working
- ✅ Comprehensive portfolio documentation
- ✅ Demo script and presentation ready
- ✅ Tagged as v1.0.0-mvp

---

**Status:** Phase 1 COMPLETE, Phase 2 READY  
**Last Updated:** May 20, 2026  
**Created by:** Implementation Plan Generator
