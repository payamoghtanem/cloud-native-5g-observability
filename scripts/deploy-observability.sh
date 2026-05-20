#!/bin/bash

# deploy-observability.sh
# Deploy Observability Stack (Prometheus, Grafana, Alertmanager)
# Usage: ./scripts/deploy-observability.sh

set -e

echo "======================================"
echo "Deploying Observability Stack"
echo "======================================"
echo ""

# Verify namespace exists
echo "Verifying observability namespace exists..."
kubectl get namespace observability || (echo "Namespace not found!"; exit 1)
echo "✓ Namespace ready"
echo ""

# Deploy Prometheus ConfigMap and Alert Rules
echo "Creating Prometheus configuration..."
kubectl apply -f observability/prometheus/configmap.yaml
kubectl apply -f observability/prometheus/alert-rules.yaml
echo "✓ Prometheus config created"
echo ""

# Deploy Prometheus
echo "Deploying Prometheus..."
kubectl apply -f observability/prometheus/deployment.yaml
echo "Waiting for Prometheus pod..."
kubectl wait --for=condition=Ready pod -l app=prometheus -n observability --timeout=300s
echo "✓ Prometheus deployed"
echo ""

# Deploy Grafana
echo "Deploying Grafana..."
kubectl apply -f observability/grafana/deployment.yaml
echo "Waiting for Grafana pod..."
kubectl wait --for=condition=Ready pod -l app=grafana -n observability --timeout=300s
echo "✓ Grafana deployed"
echo ""

# Deploy Alertmanager
echo "Deploying Alertmanager..."
kubectl apply -f observability/alertmanager/deployment.yaml
echo "Waiting for Alertmanager pod..."
kubectl wait --for=condition=Ready pod -l app=alertmanager -n observability --timeout=300s
echo "✓ Alertmanager deployed"
echo ""

# Verify pods
echo "Observability Stack Status:"
kubectl get pods -n observability
echo ""

echo "Services:"
kubectl get svc -n observability
echo ""

# Verify Prometheus targets
echo "Waiting a moment for Prometheus to start scraping..."
sleep 5
echo ""

echo "======================================"
echo "Observability Stack Deployment Complete!"
echo "======================================"
echo ""
echo "Access the UIs:"
echo ""
echo "Prometheus:"
echo "  kubectl port-forward -n observability svc/prometheus-svc 9090:9090"
echo "  Then open: http://localhost:9090"
echo ""
echo "Grafana:"
echo "  kubectl port-forward -n observability svc/grafana-svc 3000:3000"
echo "  Then open: http://localhost:3000 (admin/admin)"
echo ""
echo "Alertmanager:"
echo "  kubectl port-forward -n observability svc/alertmanager-svc 9093:9093"
echo "  Then open: http://localhost:9093"
echo ""
echo "Verify Prometheus is scraping 5G core:"
echo "  1. Port-forward to Prometheus"
echo "  2. Go to Status → Targets"
echo "  3. Check that '5gc-core' target shows 'UP'"
echo ""
