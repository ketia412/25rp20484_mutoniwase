#!/bin/bash

##############################################################################
# Deployment Script for 25rp20484_mutoniwase Feedback System
# Description: Automates deployment to Kubernetes cluster
# Usage: ./deploy.sh [--env production|staging] [--version v1.0]
##############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="25rp20484-mutoniwase"
APP_NAME="feedback-app"
IMAGE_NAME="25rp20484-mutoniwase/feedback-app"
DEFAULT_VERSION="v1.0"
ENVIRONMENT="production"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --env)
      ENVIRONMENT="$2"
      shift 2
      ;;
    --version)
      VERSION="$2"
      shift 2
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      exit 1
      ;;
  esac
done

VERSION=${VERSION:-$DEFAULT_VERSION}

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     25rp20484_mutoniwase Feedback System Deployment       ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Environment:${NC} $ENVIRONMENT"
echo -e "${GREEN}Version:${NC} $VERSION"
echo -e "${GREEN}Namespace:${NC} $NAMESPACE"
echo ""

# Function: Print step
print_step() {
  echo -e "${YELLOW}➜ $1${NC}"
}

# Function: Print success
print_success() {
  echo -e "${GREEN}✓ $1${NC}"
}

# Function: Print error
print_error() {
  echo -e "${RED}✗ $1${NC}"
}

# Step 1: Pre-deployment checks
print_step "Step 1/8: Running pre-deployment checks..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
  print_error "kubectl is not installed"
  exit 1
fi

# Check if docker is running
if ! docker info &> /dev/null; then
  print_error "Docker is not running"
  exit 1
fi

# Check if Kubernetes cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
  print_error "Cannot connect to Kubernetes cluster"
  exit 1
fi

print_success "Pre-deployment checks passed"

# Step 2: Build Docker image
print_step "Step 2/8: Building Docker image..."
cd "$(dirname "$0")/.."

docker build -t ${IMAGE_NAME}:${VERSION} -f docker/Dockerfile . || {
  print_error "Docker build failed"
  exit 1
}

docker tag ${IMAGE_NAME}:${VERSION} ${IMAGE_NAME}:latest
print_success "Docker image built successfully"

# Step 3: Test Docker image
print_step "Step 3/8: Testing Docker image..."
CONTAINER_ID=$(docker run -d --rm -p 8082:80 ${IMAGE_NAME}:${VERSION})
sleep 5

if docker ps | grep -q $CONTAINER_ID; then
  docker stop $CONTAINER_ID > /dev/null
  print_success "Docker image test passed"
else
  print_error "Docker image test failed"
  exit 1
fi

# Step 4: Create/Update namespace
print_step "Step 4/8: Creating/Updating Kubernetes namespace..."
kubectl apply -f k8s/namespace.yaml || {
  print_error "Failed to create namespace"
  exit 1
}
print_success "Namespace ready"

# Step 5: Apply ConfigMap
print_step "Step 5/8: Applying ConfigMap..."
kubectl apply -f k8s/configmap.yaml || {
  print_error "Failed to apply ConfigMap"
  exit 1
}
print_success "ConfigMap applied"

# Step 6: Deploy MySQL
print_step "Step 6/8: Deploying MySQL database..."
kubectl apply -f k8s/mysql-deployment.yaml || {
  print_error "Failed to deploy MySQL"
  exit 1
}

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
kubectl wait --for=condition=ready pod -l app=mysql -n ${NAMESPACE} --timeout=120s || {
  print_error "MySQL failed to start"
  exit 1
}
print_success "MySQL deployed successfully"

# Step 7: Deploy Application
print_step "Step 7/8: Deploying application..."

# Update image in deployment file
sed -i.bak "s|image:.*|image: ${IMAGE_NAME}:${VERSION}|" k8s/app-deployment.yaml

kubectl apply -f k8s/app-deployment.yaml || {
  print_error "Failed to deploy application"
  exit 1
}

# Wait for deployment to complete
echo "Waiting for application rollout..."
kubectl rollout status deployment/${APP_NAME} -n ${NAMESPACE} --timeout=180s || {
  print_error "Deployment rollout failed"
  exit 1
}
print_success "Application deployed successfully"

# Step 8: Apply Ingress
print_step "Step 8/8: Applying Ingress rules..."
kubectl apply -f k8s/ingress.yaml || {
  print_error "Failed to apply Ingress"
  exit 1
}
print_success "Ingress rules applied"

# Post-deployment verification
echo ""
print_step "Post-deployment verification..."

# Check pod status
echo ""
echo "Pod Status:"
kubectl get pods -n ${NAMESPACE}

# Check services
echo ""
echo "Services:"
kubectl get svc -n ${NAMESPACE}

# Run smoke test
echo ""
print_step "Running smoke tests..."

PODS=$(kubectl get pods -n ${NAMESPACE} -l app=${APP_NAME} -o jsonpath='{.items[*].metadata.name}')

for POD in $PODS; do
  echo "Testing pod: $POD"
  kubectl exec -n ${NAMESPACE} $POD -- curl -f http://localhost/health.php &> /dev/null && \
    print_success "Health check passed for $POD" || \
    print_error "Health check failed for $POD"
done

# Generate deployment report
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
REPORT_FILE="logs/deployment-${VERSION}-$(date +%Y%m%d-%H%M%S).log"
mkdir -p logs

cat > $REPORT_FILE << EOF
═══════════════════════════════════════════════════════════════
Deployment Report - 25rp20484_mutoniwase Feedback System
═══════════════════════════════════════════════════════════════

Timestamp: ${TIMESTAMP}
Environment: ${ENVIRONMENT}
Version: ${VERSION}
Namespace: ${NAMESPACE}

Deployment Status: SUCCESS

Pod Status:
$(kubectl get pods -n ${NAMESPACE})

Service Status:
$(kubectl get svc -n ${NAMESPACE})

Ingress Status:
$(kubectl get ingress -n ${NAMESPACE})

═══════════════════════════════════════════════════════════════
EOF

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           Deployment Completed Successfully! 🚀           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Deployment report saved to: ${REPORT_FILE}${NC}"
echo ""
echo -e "${YELLOW}Access your application at:${NC}"
echo -e "  • Application: http://localhost:8080"
echo -e "  • PHPMyAdmin:  http://localhost:8081"
echo ""
echo -e "${YELLOW}Useful commands:${NC}"
echo -e "  • View logs:   kubectl logs -f deployment/${APP_NAME} -n ${NAMESPACE}"
echo -e "  • View pods:   kubectl get pods -n ${NAMESPACE}"
echo -e "  • Scale:       kubectl scale deployment/${APP_NAME} --replicas=5 -n ${NAMESPACE}"
echo ""