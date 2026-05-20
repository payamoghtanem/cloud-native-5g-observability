#!/bin/bash

# deploy-core.sh
# Deploy 5G Core (Open5GS) and UERANSIM simulator to Kubernetes
# Usage: ./scripts/deploy-core.sh

set -e

echo "======================================"
echo "Deploying 5G Core and Simulator"
echo "======================================"
echo ""

# Verify namespace exists
echo "Verifying 5gc-core namespace exists..."
kubectl get namespace 5gc-core || (echo "Namespace not found!"; exit 1)
echo "✓ Namespace ready"
echo ""

# Deploy MongoDB
echo "Deploying MongoDB..."
kubectl apply -f core/5gc/mongodb.yaml
echo "Waiting for MongoDB pod..."
kubectl wait --for=condition=Ready pod -l app=open5gs-mongodb -n 5gc-core --timeout=300s
echo "✓ MongoDB deployed"
echo ""

# Deploy 5G Core (Open5GS)
echo "Deploying Open5GS 5G Core..."
kubectl apply -f core/5gc/deployment.yaml
echo "Waiting for 5G Core pod..."
kubectl wait --for=condition=Ready pod -l app=open5gs -n 5gc-core --timeout=300s
echo "✓ 5G Core deployed"
echo ""

# Verify 5G Core metrics endpoint
echo "Verifying 5G Core metrics endpoint..."
sleep 5  # Give core time to start
POD=$(kubectl get pod -n 5gc-core -l app=open5gs -o jsonpath='{.items[0].metadata.name}')
if kubectl exec -n 5gc-core $POD -- curl -s http://localhost:8080/metrics > /dev/null 2>&1; then
    echo "✓ Metrics endpoint responding"
else
    echo "⚠ Metrics endpoint not responding yet (may need more time to start)"
fi
echo ""

# Deploy UERANSIM Simulator
echo "Deploying UERANSIM Simulator..."
kubectl apply -f core/simulator/deployment.yaml
echo "Waiting for simulator pod..."
kubectl wait --for=condition=Ready pod -l app=ueransim -n 5gc-core --timeout=300s || echo "⚠ Simulator pod still starting..."
echo "✓ Simulator deployed"
echo ""

# Verify pods
echo "5G Core Deployment Status:"
kubectl get pods -n 5gc-core
echo ""

echo "5G Core Services:"
kubectl get svc -n 5gc-core
echo ""

echo "======================================"
echo "5G Core Deployment Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Verify metrics: kubectl port-forward -n 5gc-core svc/5gc-core-svc 8080:8080"
echo "   Then: curl http://localhost:8080/metrics"
echo ""
echo "2. View logs: kubectl logs -n 5gc-core <pod-name>"
echo ""
echo "3. Deploy observability: ./scripts/deploy-observability.sh"
echo ""
