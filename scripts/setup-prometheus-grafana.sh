#!/bin/bash

##############################################################################
# Prometheus & Grafana Setup Script
# For 25rp20484_mutoniwase Feedback Management System
# Description: Automated setup for monitoring stack
##############################################################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Prometheus & Grafana Setup - 25rp20484_mutoniwase      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Stop existing containers
echo -e "${YELLOW}Step 1/7: Stopping existing containers...${NC}"
cd "$(dirname "$0")/../docker"
docker-compose down 2>/dev/null || true
echo -e "${GREEN}✓ Containers stopped${NC}"
echo ""

# Step 2: Create directories
echo -e "${YELLOW}Step 2/7: Creating required directories...${NC}"
mkdir -p grafana/provisioning/datasources
mkdir -p grafana/provisioning/dashboards
mkdir -p grafana/dashboards
echo -e "${GREEN}✓ Directories created${NC}"
echo ""

# Step 3: Verify files exist
echo -e "${YELLOW}Step 3/7: Verifying configuration files...${NC}"

FILES_TO_CHECK=(
    "prometheus.yml"
    "docker-compose.yml"
    "grafana/provisioning/datasources/prometheus.yml"
    "grafana/provisioning/dashboards/dashboard.yml"
    "grafana/dashboards/feedback-system-dashboard.json"
    "../public/metrics.php"
)

ALL_FILES_EXIST=true
for file in "${FILES_TO_CHECK[@]}"; do
    if [ -f "$file" ]; then
        echo -e "  ${GREEN}✓${NC} $file"
    else
        echo -e "  ${RED}✗${NC} $file ${RED}(MISSING)${NC}"
        ALL_FILES_EXIST=false
    fi
done

if [ "$ALL_FILES_EXIST" = false ]; then
    echo ""
    echo -e "${RED}Error: Some files are missing. Please create them first.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ All files present${NC}"
echo ""

# Step 4: Start containers
echo -e "${YELLOW}Step 4/7: Starting all containers...${NC}"
docker-compose up -d

echo -e "${GREEN}✓ Containers starting...${NC}"
echo ""

# Step 5: Wait for services
echo -e "${YELLOW}Step 5/7: Waiting for services to be ready (30 seconds)...${NC}"
sleep 30

# Step 6: Check container status
echo -e "${YELLOW}Step 6/7: Checking container status...${NC}"
echo ""
docker-compose ps
echo ""

# Step 7: Verify endpoints
echo -e "${YELLOW}Step 7/7: Verifying endpoints...${NC}"

# Check Prometheus
if curl -s http://localhost:9090/-/healthy > /dev/null; then
    echo -e "  ${GREEN}✓${NC} Prometheus: http://localhost:9090"
else
    echo -e "  ${RED}✗${NC} Prometheus: Failed to start"
fi

# Check Grafana
if curl -s http://localhost:3000/api/health > /dev/null; then
    echo -e "  ${GREEN}✓${NC} Grafana: http://localhost:3000"
else
    echo -e "  ${RED}✗${NC} Grafana: Failed to start"
fi

# Check Metrics endpoint
if curl -s http://localhost:8080/metrics.php | grep -q "feedback_total_submissions"; then
    echo -e "  ${GREEN}✓${NC} Metrics: http://localhost:8080/metrics.php"
else
    echo -e "  ${YELLOW}⚠${NC} Metrics: May not be ready yet"
fi

# Check Application
if curl -s http://localhost:8080/health.php | grep -q "healthy"; then
    echo -e "  ${GREEN}✓${NC} Application: http://localhost:8080"
else
    echo -e "  ${YELLOW}⚠${NC} Application: May not be ready yet"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║             Setup Complete! 🎉                             ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BLUE}Access your services:${NC}"
echo ""
echo -e "  📊 ${YELLOW}Grafana:${NC}        http://localhost:3000"
echo -e "     Username: admin"
echo -e "     Password: admin123"
echo ""
echo -e "  📈 ${YELLOW}Prometheus:${NC}     http://localhost:9090"
echo ""
echo -e "  🌐 ${YELLOW}Application:${NC}    http://localhost:8080"
echo ""
echo -e "  📊 ${YELLOW}Monitoring:${NC}     http://localhost:8080/admin/monitoring.php"
echo ""
echo -e "  📊 ${YELLOW}Metrics:${NC}        http://localhost:8080/metrics.php"
echo ""
echo -e "  🗄️  ${YELLOW}PHPMyAdmin:${NC}     http://localhost:8081"
echo ""

echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo -e "1. Open Grafana at http://localhost:3000"
echo -e "2. Login with admin/admin123"
echo -e "3. Go to Dashboards → Browse"
echo -e "4. Open '25rp20484_mutoniwase - Feedback System Monitoring'"
echo -e "5. Start exploring your metrics!"
echo ""

echo -e "${BLUE}Useful Commands:${NC}"
echo ""
echo -e "  View logs:        docker-compose logs -f"
echo -e "  Stop services:    docker-compose down"
echo -e "  Restart:          docker-compose restart"
echo -e "  View metrics:     curl http://localhost:8080/metrics.php"
echo ""

# Check Prometheus targets
echo -e "${YELLOW}Checking Prometheus targets...${NC}"
sleep 5

TARGETS=$(curl -s http://localhost:9090/api/v1/targets 2>/dev/null | grep -o '"health":"[^"]*"' | grep -c 'up' || echo 0)
TOTAL_TARGETS=$(curl -s http://localhost:9090/api/v1/targets 2>/dev/null | grep -o '"health":"[^"]*"' | wc -l || echo 0)

if [ "$TARGETS" -gt 0 ]; then
    echo -e "  ${GREEN}✓${NC} $TARGETS/$TOTAL_TARGETS targets are UP"
    echo -e "  View all targets: http://localhost:9090/targets"
else
    echo -e "  ${YELLOW}⚠${NC} Targets are still initializing, check again in 1 minute"
fi

echo ""
echo -e "${GREEN}Setup completed successfully! 🚀${NC}"
echo ""