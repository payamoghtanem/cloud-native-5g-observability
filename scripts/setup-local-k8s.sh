#!/bin/bash

# setup-local-k8s.sh
# Initialize local Kubernetes cluster using k3d
# Usage: ./scripts/setup-local-k8s.sh

set -e

echo "======================================"
echo "Setting up local Kubernetes cluster"
echo "======================================"

# Check if k3d is installed
if ! command -v k3d &> /dev/null; then
    echo "ERROR: k3d is not installed."
    echo "Install k3d from: https://k3d.io/"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl is not installed."
    echo "Install kubectl from: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Cluster configuration
CLUSTER_NAME="5g-observability-local"
WORKERS=2
SERVERS=1
MEMORY="4GB"

echo "Creating k3d cluster: $CLUSTER_NAME"
echo "  Servers: $SERVERS"
echo "  Workers: $WORKERS"
echo "  Memory per node: $MEMORY"
echo ""

# Create cluster
k3d cluster create "$CLUSTER_NAME" \
    --servers "$SERVERS" \
    --agents "$WORKERS" \
    --memory "$MEMORY@all" \
    --ports "80:80@loadbalancer" \
    --ports "443:443@loadbalancer" \
    --wait

echo ""
echo "Cluster created successfully!"
echo ""

# Verify cluster is ready
echo "Verifying cluster status..."
kubectl cluster-info
echo ""

echo "Nodes:"
kubectl get nodes
echo ""

# Wait for nodes to be Ready
echo "Waiting for all nodes to be Ready..."
kubectl wait --for=condition=Ready node --all --timeout=300s
echo "All nodes are Ready!"
echo ""

# Install metrics-server (required for HPA and monitoring)
echo "Installing metrics-server..."
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl wait --for=condition=Ready pod -l k8s-app=metrics-server -n kube-system --timeout=300s
echo "Metrics-server installed!"
echo ""

# Create namespaces
echo "Creating Kubernetes namespaces..."
kubectl create namespace 5gc-core || true
kubectl create namespace observability || true
kubectl create namespace monitoring || true
echo "Namespaces created!"
echo ""

# Verify setup
echo "Final verification:"
echo ""
echo "Namespaces:"
kubectl get namespaces
echo ""

echo "Nodes:"
kubectl get nodes -o wide
echo ""

echo "======================================"
echo "Setup Complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Deploy 5G core: ./scripts/deploy-core.sh"
echo "2. Deploy observability: ./scripts/deploy-observability.sh"
echo ""
echo "Access cluster:"
echo "  kubectl get pods -A"
echo "  kubectl get svc -A"
echo ""
echo "Delete cluster when done:"
echo "  k3d cluster delete $CLUSTER_NAME"
echo ""
