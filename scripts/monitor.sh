#!/bin/bash

##############################################################################
# Monitoring Script for 25rp20484_mutoniwase Feedback System
# Description: Monitors system health and generates reports
# Usage: ./monitor.sh [--interval SECONDS] [--continuous yes|no]
##############################################################################

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
NAMESPACE="25rp20484-mutoniwase"
APP_NAME="feedback-app"
INTERVAL=60
CONTINUOUS="no"
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
ALERT_LOG="logs/alerts.log"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --interval)
      INTERVAL="$2"
      shift 2
      ;;
    --continuous)
      CONTINUOUS="$2"
      shift 2
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      exit 1
      ;;
  esac
done

mkdir -p logs

# Function: Print header
print_header() {
  clear
  echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${BLUE}║   25rp20484_mutoniwase Feedback System Monitor            ║${NC}"
  echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
  echo -e "${CYAN}Monitoring Namespace: ${NAMESPACE}${NC}"
  echo -e "${CYAN}Check Interval: ${INTERVAL}s${NC}"
  echo -e "${CYAN}Timestamp: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
  echo ""
}

# Function: Check pod status
check_pods() {
  echo -e "${YELLOW}═══ Pod Status ═══${NC}"
  
  PODS=$(kubectl get pods -n ${NAMESPACE} -o json)
  TOTAL_PODS=$(echo $PODS | jq '.items | length')
  RUNNING_PODS=$(echo $PODS | jq '[.items[] | select(.status.phase=="Running")] | length')
  
  echo -e "Total Pods: ${TOTAL_PODS}"
  echo -e "Running: ${GREEN}${RUNNING_PODS}${NC}"
  
  kubectl get pods -n ${NAMESPACE} --no-headers | while read line; do
    POD_NAME=$(echo $line | awk '{print $1}')
    STATUS=$(echo $line | awk '{print $3}')
    RESTARTS=$(echo $line | awk '{print $4}')
    
    if [ "$STATUS" == "Running" ]; then
      echo -e "  ${GREEN}✓${NC} $POD_NAME - $STATUS (Restarts: $RESTARTS)"
    else
      echo -e "  ${RED}✗${NC} $POD_NAME - $STATUS (Restarts: $RESTARTS)"
      log_alert "Pod $POD_NAME is not running - Status: $STATUS"
    fi
  done
  echo ""
}

# Function: Check resource usage
check_resources() {
  echo -e "${YELLOW}═══ Resource Usage ═══${NC}"
  
  # Check if metrics-server is available
  if ! kubectl top nodes &> /dev/null; then
    echo -e "${YELLOW}⚠ Metrics server not available${NC}"
    echo ""
    return
  fi
  
  kubectl top pods -n ${NAMESPACE} --no-headers 2>/dev/null | while read line; do
    POD_NAME=$(echo $line | awk '{print $1}')
    CPU=$(echo $line | awk '{print $2}' | sed 's/m//')
    MEMORY=$(echo $line | awk '{print $3}' | sed 's/Mi//')
    
    # CPU check
    if [ ! -z "$CPU" ] && [ "$CPU" -gt "$CPU_THRESHOLD" ]; then
      echo -e "  ${RED}⚠${NC} $POD_NAME - CPU: ${RED}${CPU}m${NC} (>${CPU_THRESHOLD}m)"
      log_alert "High CPU usage on $POD_NAME: ${CPU}m"
    else
      echo -e "  ${GREEN}✓${NC} $POD_NAME - CPU: ${CPU}m"
    fi
    
    # Memory check
    if [ ! -z "$MEMORY" ] && [ "$MEMORY" -gt "$MEMORY_THRESHOLD" ]; then
      echo -e "  ${RED}⚠${NC} $POD_NAME - Memory: ${RED}${MEMORY}Mi${NC} (>${MEMORY_THRESHOLD}Mi)"
      log_alert "High memory usage on $POD_NAME: ${MEMORY}Mi"
    else
      echo -e "  ${GREEN}✓${NC} $POD_NAME - Memory: ${MEMORY}Mi"
    fi
  done
  echo ""
}

# Function: Check services
check_services() {
  echo -e "${YELLOW}═══ Service Status ═══${NC}"
  
  kubectl get svc -n ${NAMESPACE} --no-headers | while read line; do
    SVC_NAME=$(echo $line | awk '{print $1}')
    TYPE=$(echo $line | awk '{print $2}')
    CLUSTER_IP=$(echo $line | awk '{print $3}')
    
    echo -e "  ${GREEN}✓${NC} $SVC_NAME ($TYPE) - $CLUSTER_IP"
  done
  echo ""
}

# Function: Check application health
check_app_health() {
  echo -e "${YELLOW}═══ Application Health ═══${NC}"
  
  PODS=$(kubectl get pods -n ${NAMESPACE} -l app=${APP_NAME} -o jsonpath='{.items[*].metadata.name}')
  
  for POD in $PODS; do
    HEALTH_STATUS=$(kubectl exec -n ${NAMESPACE} $POD -- curl -s http://localhost/health.php 2>/dev/null)
    
    if echo "$HEALTH_STATUS" | grep -q '"status":"healthy"'; then
      echo -e "  ${GREEN}✓${NC} $POD - Healthy"
    else
      echo -e "  ${RED}✗${NC} $POD - Unhealthy"
      log_alert "Health check failed for $POD"
    fi
  done
  echo ""
}

# Function: Check deployment status
check_deployment() {
  echo -e "${YELLOW}═══ Deployment Status ═══${NC}"
  
  DEPLOYMENT_STATUS=$(kubectl get deployment ${APP_NAME} -n ${NAMESPACE} -o json)
  
  DESIRED=$(echo $DEPLOYMENT_STATUS | jq '.spec.replicas')
  CURRENT=$(echo $DEPLOYMENT_STATUS | jq '.status.replicas // 0')
  READY=$(echo $DEPLOYMENT_STATUS | jq '.status.readyReplicas // 0')
  AVAILABLE=$(echo $DEPLOYMENT_STATUS | jq '.status.availableReplicas // 0')
  
  echo -e "  Desired Replicas: $DESIRED"
  echo -e "  Current Replicas: $CURRENT"
  
  if [ "$READY" -eq "$DESIRED" ]; then
    echo -e "  Ready Replicas: ${GREEN}$READY${NC}"
  else
    echo -e "  Ready Replicas: ${RED}$READY${NC}"
    log_alert "Not all replicas are ready: $READY/$DESIRED"
  fi
  
  echo -e "  Available Replicas: $AVAILABLE"
  echo ""
}

# Function: Check recent events
check_events() {
  echo -e "${YELLOW}═══ Recent Events ═══${NC}"
  
  kubectl get events -n ${NAMESPACE} --sort-by='.lastTimestamp' | tail -n 5
  echo ""
}

# Function: Log alert
log_alert() {
  TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
  echo "[$TIMESTAMP] ALERT: $1" >> $ALERT_LOG
}

# Function: Generate monitoring report
generate_report() {
  TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
  REPORT_FILE="logs/monitor-report-$(date +%Y%m%d-%H%M%S).log"
  
  cat > $REPORT_FILE << EOF
═══════════════════════════════════════════════════════════════
Monitoring Report - 25rp20484_mutoniwase Feedback System
═══════════════════════════════════════════════════════════════

Timestamp: ${TIMESTAMP}
Namespace: ${NAMESPACE}

Pod Status:
$(kubectl get pods -n ${NAMESPACE})

Service Status:
$(kubectl get svc -n ${NAMESPACE})

Deployment Status:
$(kubectl get deployment -n ${NAMESPACE})

Resource Usage:
$(kubectl top pods -n ${NAMESPACE} 2>/dev/null || echo "Metrics not available")

Recent Events:
$(kubectl get events -n ${NAMESPACE} --sort-by='.lastTimestamp' | tail -n 10)

═══════════════════════════════════════════════════════════════
EOF
  
  echo -e "${GREEN}Report generated: ${REPORT_FILE}${NC}"
}

# Function: Main monitoring loop
monitor() {
  print_header
  check_pods
  check_resources
  check_services
  check_app_health
  check_deployment
  check_events
  
  echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
  echo -e "${GREEN}Monitoring check completed at $(date '+%H:%M:%S')${NC}"
  echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
  echo ""
  
  if [ "$CONTINUOUS" == "yes" ]; then
    echo -e "${YELLOW}Next check in ${INTERVAL} seconds... (Press Ctrl+C to stop)${NC}"
    sleep $INTERVAL
  fi
}

# Main execution
if [ "$CONTINUOUS" == "yes" ]; then
  echo -e "${GREEN}Starting continuous monitoring (Interval: ${INTERVAL}s)${NC}"
  echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
  echo ""
  
  while true; do
    monitor
  done
else
  monitor
  generate_report
fi