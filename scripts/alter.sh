#!/bin/bash

##############################################################################
# Alert Script for 25rp20484_mutoniwase Feedback System
# Description: Monitors system and sends alerts when thresholds are exceeded
# Usage: ./alert.sh [--check all|cpu|memory|pods]
##############################################################################

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

# Configuration
NAMESPACE="25rp20484-mutoniwase"
APP_NAME="feedback-app"
ALERT_LOG="logs/alerts.log"
ALERT_EMAIL="" # Add email if needed
SLACK_WEBHOOK="" # Add Slack webhook if needed

# Thresholds
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=85
POD_RESTART_THRESHOLD=3

# Create logs directory
mkdir -p logs

# Function: Log alert
log_alert() {
    local severity=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    echo "[$timestamp] [$severity] $message" >> $ALERT_LOG
    echo -e "${RED}ALERT [$severity]:${NC} $message"
}

# Function: Send notification
send_notification() {
    local title=$1
    local message=$2
    
    # Log to file
    log_alert "NOTIFICATION" "$title: $message"
    
    # Send email if configured
    if [ ! -z "$ALERT_EMAIL" ]; then
        echo "$message" | mail -s "[$title] 25rp20484_mutoniwase Alert" $ALERT_EMAIL
    fi
    
    # Send to Slack if configured
    if [ ! -z "$SLACK_WEBHOOK" ]; then
        curl -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"*[$title]* $message\"}" \
            $SLACK_WEBHOOK 2>/dev/null
    fi
}

# Check: CPU Usage
check_cpu() {
    echo -e "${YELLOW}Checking CPU usage...${NC}"
    
    if ! kubectl top pods -n $NAMESPACE &> /dev/null; then
        echo "Metrics server not available"
        return
    fi
    
    kubectl top pods -n $NAMESPACE --no-headers 2>/dev/null | while read line; do
        POD_NAME=$(echo $line | awk '{print $1}')
        CPU=$(echo $line | awk '{print $2}' | sed 's/m//')
        
        if [ ! -z "$CPU" ] && [ "$CPU" -gt "$CPU_THRESHOLD" ]; then
            send_notification "HIGH CPU" "Pod $POD_NAME CPU usage: ${CPU}m (Threshold: ${CPU_THRESHOLD}m)"
        fi
    done
}

# Check: Memory Usage
check_memory() {
    echo -e "${YELLOW}Checking memory usage...${NC}"
    
    if ! kubectl top pods -n $NAMESPACE &> /dev/null; then
        echo "Metrics server not available"
        return
    fi
    
    kubectl top pods -n $NAMESPACE --no-headers 2>/dev/null | while read line; do
        POD_NAME=$(echo $line | awk '{print $1}')
        MEMORY=$(echo $line | awk '{print $3}' | sed 's/Mi//')
        
        if [ ! -z "$MEMORY" ] && [ "$MEMORY" -gt "$MEMORY_THRESHOLD" ]; then
            send_notification "HIGH MEMORY" "Pod $POD_NAME memory usage: ${MEMORY}Mi (Threshold: ${MEMORY_THRESHOLD}Mi)"
        fi
    done
}

# Check: Pod Status
check_pods() {
    echo -e "${YELLOW}Checking pod status...${NC}"
    
    # Check for non-running pods
    NOT_RUNNING=$(kubectl get pods -n $NAMESPACE --no-headers | grep -v "Running" | wc -l)
    
    if [ "$NOT_RUNNING" -gt 0 ]; then
        PODS=$(kubectl get pods -n $NAMESPACE --no-headers | grep -v "Running" | awk '{print $1}')
        send_notification "POD STATUS" "Found $NOT_RUNNING non-running pods: $PODS"
    fi
    
    # Check for high restart counts
    kubectl get pods -n $NAMESPACE --no-headers | while read line; do
        POD_NAME=$(echo $line | awk '{print $1}')
        RESTARTS=$(echo $line | awk '{print $4}')
        
        if [ "$RESTARTS" -gt "$POD_RESTART_THRESHOLD" ]; then
            send_notification "POD RESTARTS" "Pod $POD_NAME has restarted $RESTARTS times (Threshold: $POD_RESTART_THRESHOLD)"
        fi
    done
}

# Check: Database Connection
check_database() {
    echo -e "${YELLOW}Checking database connection...${NC}"
    
    MYSQL_POD=$(kubectl get pods -n $NAMESPACE -l app=mysql -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    
    if [ -z "$MYSQL_POD" ]; then
        send_notification "DATABASE" "MySQL pod not found"
        return
    fi
    
    if ! kubectl exec -n $NAMESPACE $MYSQL_POD -- mysqladmin ping -u root -prootpass123 &> /dev/null; then
        send_notification "DATABASE" "MySQL is not responding"
    fi
}

# Check: Application Health
check_app_health() {
    echo -e "${YELLOW}Checking application health...${NC}"
    
    PODS=$(kubectl get pods -n $NAMESPACE -l app=$APP_NAME -o jsonpath='{.items[*].metadata.name}')
    
    for POD in $PODS; do
        HEALTH_CHECK=$(kubectl exec -n $NAMESPACE $POD -- curl -s http://localhost/health.php 2>/dev/null)
        
        if ! echo "$HEALTH_CHECK" | grep -q '"status":"healthy"'; then
            send_notification "HEALTH CHECK" "Pod $POD failed health check"
        fi
    done
}

# Check: Disk Space
check_disk() {
    echo -e "${YELLOW}Checking disk space...${NC}"
    
    PODS=$(kubectl get pods -n $NAMESPACE -o jsonpath='{.items[*].metadata.name}')
    
    for POD in $PODS; do
        DISK_USAGE=$(kubectl exec -n $NAMESPACE $POD -- df / | tail -n 1 | awk '{print $5}' | sed 's/%//' 2>/dev/null)
        
        if [ ! -z "$DISK_USAGE" ] && [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
            send_notification "DISK SPACE" "Pod $POD disk usage: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
        fi
    done
}

# Check: Deployment Status
check_deployment() {
    echo -e "${YELLOW}Checking deployment status...${NC}"
    
    DEPLOYMENT_STATUS=$(kubectl get deployment $APP_NAME -n $NAMESPACE -o json 2>/dev/null)
    
    if [ -z "$DEPLOYMENT_STATUS" ]; then
        send_notification "DEPLOYMENT" "Deployment not found"
        return
    fi
    
    DESIRED=$(echo $DEPLOYMENT_STATUS | jq '.spec.replicas')
    READY=$(echo $DEPLOYMENT_STATUS | jq '.status.readyReplicas // 0')
    
    if [ "$READY" -lt "$DESIRED" ]; then
        send_notification "DEPLOYMENT" "Only $READY/$DESIRED replicas are ready"
    fi
}

# Main execution
CHECK_TYPE=${1:-all}

echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║    25rp20484_mutoniwase Alert System                      ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Starting alert checks at $(date)"
echo ""

case $CHECK_TYPE in
    all)
        check_pods
        check_cpu
        check_memory
        check_disk
        check_database
        check_app_health
        check_deployment
        ;;
    cpu)
        check_cpu
        ;;
    memory)
        check_memory
        ;;
    pods)
        check_pods
        ;;
    database)
        check_database
        ;;
    health)
        check_app_health
        ;;
    disk)
        check_disk
        ;;
    deployment)
        check_deployment
        ;;
    *)
        echo "Unknown check type: $CHECK_TYPE"
        echo "Usage: $0 [all|cpu|memory|pods|database|health|disk|deployment]"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Alert check completed at $(date)${NC}"
echo -e "${GREEN}Alerts logged to: $ALERT_LOG${NC}"