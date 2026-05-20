# System Architecture

## Overview

This document describes the cloud-native 5G observability platform architecture, components, responsibilities, and data flows.

## High-Level Architecture

```
┌──────────────────────────────────────────────────────────────┐
│                    Kubernetes Cluster                        │
│                    (Local or Cloud)                          │
│                                                              │
│  ┌─────────────────────────────────────────────────────────┐│
│  │ Namespace: 5gc-core                                     ││
│  │                                                         ││
│  │  ┌──────────────────┐         ┌────────────────────┐  ││
│  │  │ Open5GS Core     │         │ UERANSIM Simulator │  ││
│  │  │ Services         │◄────────│ (Subscribers/UEs)  │  ││
│  │  │                  │         │                    │  ││
│  │  │ - AMF (Auth)     │         │ Generates network  │  ││
│  │  │ - SMF (Sessions) │         │ traffic and KPIs   │  ││
│  │  │ - UPF (Data)     │         │                    │  ││
│  │  │ - NRF (Discovery)│         └────────────────────┘  ││
│  │  │ - NSSF           │                                  ││
│  │  │                  │                                  ││
│  │  │ Port: 8080/9090  │                                  ││
│  │  │ (metrics)        │                                  ││
│  │  └────────┬─────────┘                                  ││
│  └───────────┼────────────────────────────────────────────┘│
│              │                                              │
│              │ /metrics (Prometheus format)                │
│              │                                              │
│  ┌───────────▼─────────────────────────────────────────────┐│
│  │ Namespace: observability                               ││
│  │                                                         ││
│  │  ┌──────────────────┐  scrape  ┌────────────────────┐ ││
│  │  │ Prometheus Pod   │◄─────────│ 5G Core Metrics    │ ││
│  │  │                  │          │ Endpoint           │ ││
│  │  │ - Scrapes every  │          └────────────────────┘ ││
│  │  │   15 seconds     │                                  ││
│  │  │ - Stores TSDB    │                                  ││
│  │  │ - Evaluates      │                                  ││
│  │  │   alert rules    │                                  ││
│  │  │ - Port: 9090     │                                  ││
│  │  └────────┬─────────┘                                  ││
│  │           │                                             ││
│  │           │ query                                       ││
│  │           │                                             ││
│  │  ┌────────▼─────────────────────────────────────────┐  ││
│  │  │ Grafana Pod                    Alertmanager Pod  │  ││
│  │  │                                                  │  ││
│  │  │ - Dashboards                   - Groups alerts   │  ││
│  │  │ - Queries Prometheus           - Deduplicates   │  ││
│  │  │ - Visualizes KPIs              - Routes to      │  ││
│  │  │ - Port: 3000                     notifications  │  ││
│  │  │                                 - Port: 9093    │  ││
│  │  └──────────────────────────────────────────────────┘  ││
│  └─────────────────────────────────────────────────────────┘│
│                                                              │
└──────────────────────────────────────────────────────────────┘

(Phase 2: Add Loki for logs, Tempo for traces)
```

## Component Responsibilities

### 5G Core (Open5GS)

**Purpose:** Network service providing authentication, session management, and data routing

| Service | Responsibility |
|---------|-----------------|
| **AMF** (Access & Mobility Function) | Authenticate subscribers, manage mobility |
| **SMF** (Session Management Function) | Manage user sessions, allocate IP addresses |
| **UPF** (User Plane Function) | Forward subscriber data packets |
| **NRF** (Network Repository Function) | Service discovery for other functions |
| **NSSF** (Network Slice Selection Function) | Network slice management |
| **MongoDB** | Subscriber database (credentials, profiles) |

**Metrics Exposed:**
- `open5gs_amf_subscribers_total` — total authenticated subscribers
- `open5gs_amf_auth_success_total` — successful authentications
- `open5gs_amf_auth_failures_total` — failed authentication attempts
- `open5gs_smf_sessions_active` — active sessions
- `open5gs_upf_throughput_bytes_per_sec` — data throughput
- `open5gs_upf_pdr_count` — packet detection rules
- Custom latency and performance metrics

**Network Requirements:**
- Communicates internally within `5gc-core` namespace
- Exposes metrics on port 8080/9090 for Prometheus
- Receives traffic from UERANSIM simulator

### UERANSIM Simulator

**Purpose:** Simulate mobile subscribers and user equipment (UEs)

**Responsibilities:**
- Authenticate with 5G core
- Generate network traffic (calls, data sessions)
- Trigger KPIs and events
- Emit subscriber-level metrics

**Metrics Contributed:**
- Session setup times
- Handover events
- Data session metrics

### Prometheus

**Purpose:** Collect and store metrics time-series data

**Responsibilities:**
- Scrape metrics from 5G core every 15 seconds
- Store metrics in local time-series database (TSDB)
- Evaluate alert rules (every 15 seconds)
- Expose metrics API for Grafana queries
- Handle multi-cluster federation (Phase 2)

**Key Capabilities:**
- 24-hour retention (default, configurable)
- Horizontal federation for multi-cluster
- Label-based metric identification (cluster, environment, service)
- Powerful query language (PromQL)

### Grafana

**Purpose:** Visualize metrics and create dashboards

**Responsibilities:**
- Query Prometheus for metrics
- Build dashboards with KPI panels
- Display real-time graphs and gauges
- Show alert status
- Provide drill-down and filtering

**Key Dashboards:**
- "5G Core KPIs" — main operational dashboard
- "Multi-Cluster View" (Phase 2)
- Custom dashboards per user role

### Alertmanager

**Purpose:** Manage and route alerts

**Responsibilities:**
- Receive alerts from Prometheus
- Deduplicate and group alerts
- Route to appropriate receivers (email, Slack, etc.)
- Handle alert silencing and inhibition
- Provide alert history and status

**Alert Categories:**
- **Critical:** authentication failures, data loss, component down
- **Warning:** high subscriber count, low throughput, scrape errors

## Data Flow

### Metric Collection Path

```
5G Core Services
    ↓
Metrics generated (authentication, sessions, throughput)
    ↓
Exposed on /metrics endpoint (Prometheus text format)
    ↓
Prometheus scrapes every 15s
    ↓
Metrics stored in TSDB
    ↓
Time-series data persisted locally
```

### Visualization Path

```
Grafana user opens dashboard
    ↓
Grafana queries Prometheus
    ↓
PromQL query executed (e.g., "open5gs_amf_subscribers_total")
    ↓
Prometheus returns time-series data
    ↓
Grafana renders panels
    ↓
Real-time visualization displayed
```

### Alerting Path

```
Prometheus evaluates alert rules every 15s
    ↓
Alert condition triggered (e.g., subscribers > 100 for 5 min)
    ↓
Prometheus fires alert
    ↓
Alert sent to Alertmanager
    ↓
Alertmanager groups/deduplicates
    ↓
Alert routed based on rules
    ↓
Notification sent (email, Slack, webhook)
```

## Multi-Cluster Architecture (Phase 2)

```
┌─────────────────────────────────────┐        ┌──────────────────────────────┐
│ Local Kubernetes Cluster            │        │ Cloud Kubernetes Cluster     │
│                                     │        │                              │
│ ┌──────────────────────────────────┐│        │ ┌──────────────────────────┐ │
│ │ 5G Core (Local)                  ││        │ │ 5G Core (Cloud)          │ │
│ │ Prometheus (Local Aggregator)    ││        │ │ Prometheus (Remote)      │ │
│ │ Grafana (Unified Dashboard)      ││        │ │                          │ │
│ │ Alertmanager                     ││        │ │ Exposes /federate        │ │
│ │                                  ││        │ │ endpoint                 │ │
│ └──────────────────────────────────┘│        │ └────────────┬─────────────┘ │
│                                     │        │              │                │
│         Local Prometheus ◄──federation───────► Remote Prometheus            │
│         pulls from cloud                    │                              │
│                                     │        └──────────────────────────────┘
└─────────────────────────────────────┘
            ↓
        Unified Grafana Dashboard
        (metrics from both clusters)
        with cluster labels
```

## Technology Stack Justification

| Technology | Why Chosen | Alternative |
|-----------|-----------|-------------|
| **Open5GS** | Simpler, cloud-native, production-proven | free5GC (more complex) |
| **Kubernetes** | Industry standard, production-grade | Docker Compose (limited) |
| **k3d** (local) | Fast, lightweight, feature-complete | minikube, kind |
| **Prometheus** | Industry standard metrics, powerful queries, federation | InfluxDB, Datadog |
| **Grafana** | Rich visualization, widely adopted, free | Kibana, Datadog |
| **Alertmanager** | Prometheus-native, powerful routing | Opsgenie, Pagerduty |

## Design Principles

1. **Separation of Concerns** — 5G core, metrics collection, and visualization in separate pods
2. **Declarative Infrastructure** — all config as code (YAML, Terraform)
3. **Scalability** — Prometheus federation for multi-cluster, Grafana as stateless UI
4. **Security** — network policies, RBAC, secrets management (Phase 2)
5. **Observability-First** — metrics exposed from day one
6. **Incrementalism** — start with metrics, add logs and traces later

## Security Considerations

- Network policies restrict traffic between namespaces
- Grafana auth via local credentials (LDAP/OIDC in Phase 2)
- Secrets stored in Kubernetes Secrets (sealed-secrets in Phase 2)
- Container images from trusted registries
- Non-root container execution (configured in manifests)

---

**Last Updated:** May 20, 2026
**Status:** Phase 1 (Local MVP)
