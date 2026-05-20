# Observability Setup Guide

## Overview

This document explains how the observability stack (Prometheus, Grafana, Alertmanager) integrates with the 5G core and how data flows through the system.

## Observability Architecture

```
5G Core (/metrics)
    ↓
Prometheus scrapes every 15s
    ↓
TSDB storage (24h default)
    ↓
    ├─→ Grafana queries for dashboards
    └─→ Alert rules evaluated
        ↓
        Alerts fired
        ↓
        Alertmanager groups & routes
```

## Component Details

### Prometheus

**Role:** Metrics collection, storage, and alerting engine

**Configuration:**
- Global scrape interval: 15 seconds
- Evaluation interval: 15 seconds
- Retention: 24 hours
- Storage: Local TSDB (emptyDir for MVP)

**Scrape Targets:**
- `prometheus` — self-monitoring (localhost:9090)
- `5gc-core` — 5G core metrics (5gc-core-svc.5gc-core.svc.cluster.local:8080)

**Alert Rules:**
- Defined in `observability/prometheus/alert-rules.yaml`
- Categories: high subscriber count, low throughput, auth failures, scrape errors
- Routed to Alertmanager on `alertmanager-svc.observability.svc.cluster.local:9093`

**Key Metrics from 5G Core:**
| Metric | Type | Description |
|--------|------|-------------|
| `open5gs_amf_subscribers_total` | Gauge | Total authenticated subscribers |
| `open5gs_amf_auth_success_total` | Counter | Successful authentications |
| `open5gs_amf_auth_failures_total` | Counter | Failed authentications |
| `open5gs_smf_sessions_active` | Gauge | Active data sessions |
| `open5gs_upf_throughput_bytes_per_sec` | Gauge | Data throughput rate |
| `open5gs_upf_pdr_count` | Gauge | Packet detection rules |

### Grafana

**Role:** Metrics visualization and dashboard management

**Configuration:**
- Admin credentials: admin/admin (change in production)
- Datasource: Prometheus (pre-configured)
- Dashboard provisioning: manual (Phase 2 automation)

**Key Dashboards:**
1. **5G Core KPIs** — real-time operational metrics
   - Subscriber count (gauge)
   - Active sessions (time-series)
   - Data throughput (graph)
   - Authentication rate (percentage)
   - Latency (histogram)

2. **Prometheus Health** — system observability
   - Prometheus uptime
   - Target status
   - Scrape latency

**Access:**
```bash
kubectl port-forward -n observability svc/grafana-svc 3000:3000
# Then: http://localhost:3000
```

### Alertmanager

**Role:** Alert aggregation, deduplication, and routing

**Configuration:**
- Global resolve timeout: 5 minutes
- Alert grouping: by alertname, cluster, severity
- Routing: default receiver + severity-based routing (Phase 2)

**Receivers (Phase 2):**
- Default: webhook receiver (placeholder)
- Critical: Slack #alerts-critical (configure in Phase 2)
- Warning: Slack #alerts-warning (configure in Phase 2)

**Key Alerts:**
- `HighSubscriberCount` — triggers when subscribers > 100 for 5+ minutes
- `LowDataThroughput` — triggers when throughput < 100 Mbps
- `HighAuthFailureRate` — triggers when auth failure rate > 10%
- `PrometheusScrapeFailed` — triggers when 5G core endpoint unreachable
- `AlertmanagerDown` — triggers when Alertmanager itself is down

**Access:**
```bash
kubectl port-forward -n observability svc/alertmanager-svc 9093:9093
# Then: http://localhost:9093
```

## Data Flow Details

### Metric Collection (every 15 seconds)

1. **Prometheus scheduler** wakes up
2. **Scrape target** (5gc-core:8080/metrics) is queried
3. **Prometheus text format** response received:
   ```
   # HELP open5gs_amf_subscribers_total Total authenticated subscribers
   # TYPE open5gs_amf_subscribers_total gauge
   open5gs_amf_subscribers_total{cluster="local"} 5
   ```
4. **Metrics parsed** and stored in TSDB with timestamp
5. **Labels added:** cluster=local, job=5gc-core

### Alert Evaluation (every 15 seconds)

1. **Alert rules** loaded from configmap
2. **Rule condition** evaluated: `open5gs_amf_subscribers_total > 100`
3. **State tracked:** if true for 5+ minutes, fire alert
4. **Alert object** created with labels and annotations
5. **Sent to Alertmanager** on webhook `/api/v1/alerts`

### Dashboard Query

1. **Grafana user** opens dashboard
2. **Panel query** sent to Prometheus: `open5gs_amf_subscribers_total`
3. **PromQL executed** by Prometheus
4. **Time-series data** returned: `[[timestamp1, value1], [timestamp2, value2], ...]`
5. **Grafana renders** graph/gauge

## PromQL Query Examples

```
# Current subscriber count
open5gs_amf_subscribers_total

# Subscribers in last 5 minutes (range vector)
open5gs_amf_subscribers_total[5m]

# Average throughput over 5 minutes
avg_over_time(open5gs_upf_throughput_bytes_per_sec[5m])

# Authentication failure rate
open5gs_amf_auth_failures_total / open5gs_amf_auth_attempts_total

# Alert: subscribers increasing rapidly
rate(open5gs_amf_subscribers_total[5m]) > 0.5

# Multi-cluster view (Phase 2)
open5gs_amf_subscribers_total{cluster="local"} + open5gs_amf_subscribers_total{cluster="cloud"}
```

## Troubleshooting

### Prometheus can't scrape 5G core

**Symptoms:** Target shows "DOWN" in Prometheus UI

**Causes:**
- 5G core not running: `kubectl get pods -n 5gc-core`
- Metrics endpoint not exposed: `kubectl port-forward -n 5gc-core svc/5gc-core-svc 8080:8080; curl http://localhost:8080/metrics`
- Network policy blocking: check `infra/k8s/network-policies.yaml`

**Solution:**
1. Verify 5G core pod is Running
2. Test metrics endpoint manually
3. Check Prometheus logs: `kubectl logs -n observability -l app=prometheus`

### Grafana can't reach Prometheus

**Symptoms:** "Data source is not responding" error

**Solution:**
1. Verify Prometheus is running: `kubectl get pods -n observability -l app=prometheus`
2. Check datasource config: Grafana → Configuration → Data Sources → Prometheus
3. Verify service DNS: `kubectl exec -it <grafana-pod> -n observability -- curl http://prometheus-svc.observability.svc.cluster.local:9090/-/ready`

### Alerts not firing

**Symptoms:** Alert rules show in Prometheus, but no alerts appear in Alertmanager

**Causes:**
- Alert condition not met
- Alert rules not loaded

**Solution:**
1. Check alert rule syntax: `kubectl get configmap -n observability prometheus-alert-rules -o yaml`
2. Verify Prometheus loaded rules: Prometheus UI → Alerts tab
3. Manually test condition: Prometheus UI → Graph tab, query rule condition
4. Check Alertmanager receives alerts: Alertmanager UI → Alerts tab

## Phase 2 Enhancements

- **Loki** for log aggregation
- **Tempo** for distributed tracing
- **Alert receivers:** email, Slack, PagerDuty
- **Dashboard provisioning** via code
- **Custom exporters** for application metrics
- **HA Prometheus** with remote storage

---

**Last Updated:** May 20, 2026
**Status:** MVP - Single cluster observability
