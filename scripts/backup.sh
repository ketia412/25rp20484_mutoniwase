#!/bin/bash

##############################################################################
# Backup Script for 25rp20484_mutoniwase Feedback System
# Description: Backs up MySQL database
# Usage: ./backup.sh [--retention-days DAYS]
##############################################################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
NAMESPACE="25rp20484-mutoniwase"
MYSQL_POD=""
BACKUP_DIR="backups"
RETENTION_DAYS=30
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
DB_NAME="feedback_db"
DB_USER="root"
DB_PASS="rootpass123"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --retention-days)
      RETENTION_DAYS="$2"
      shift 2
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      exit 1
      ;;
  esac
done

# Create backup directory
mkdir -p $BACKUP_DIR

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        25rp20484_mutoniwase Database Backup               ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Timestamp:${NC} $TIMESTAMP"
echo -e "${GREEN}Backup Directory:${NC} $BACKUP_DIR"
echo -e "${GREEN}Retention Period:${NC} $RETENTION_DAYS days"
echo ""

# Step 1: Find MySQL pod
echo -e "${YELLOW}Step 1/5: Locating MySQL pod...${NC}"
MYSQL_POD=$(kubectl get pods -n $NAMESPACE -l app=mysql -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "$MYSQL_POD" ]; then
    echo -e "${RED}✗ MySQL pod not found${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Found MySQL pod: $MYSQL_POD${NC}"

# Step 2: Check MySQL connectivity
echo -e "${YELLOW}Step 2/5: Testing MySQL connectivity...${NC}"
if kubectl exec -n $NAMESPACE $MYSQL_POD -- mysqladmin ping -u $DB_USER -p$DB_PASS &> /dev/null; then
    echo -e "${GREEN}✓ MySQL is responsive${NC}"
else
    echo -e "${RED}✗ MySQL is not responding${NC}"
    exit 1
fi

# Step 3: Create database backup
echo -e "${YELLOW}Step 3/5: Creating database backup...${NC}"
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql"

kubectl exec -n $NAMESPACE $MYSQL_POD -- \
    mysqldump -u $DB_USER -p$DB_PASS $DB_NAME > $BACKUP_FILE 2>/dev/null

if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -h $BACKUP_FILE | cut -f1)
    echo -e "${GREEN}✓ Backup created: $BACKUP_FILE (${BACKUP_SIZE})${NC}"
else
    echo -e "${RED}✗ Backup failed${NC}"
    exit 1
fi

# Step 4: Compress backup
echo -e "${YELLOW}Step 4/5: Compressing backup...${NC}"
gzip $BACKUP_FILE

if [ $? -eq 0 ]; then
    COMPRESSED_FILE="${BACKUP_FILE}.gz"
    COMPRESSED_SIZE=$(du -h $COMPRESSED_FILE | cut -f1)
    echo -e "${GREEN}✓ Backup compressed: $COMPRESSED_FILE (${COMPRESSED_SIZE})${NC}"
else
    echo -e "${YELLOW}⚠ Compression skipped${NC}"
    COMPRESSED_FILE=$BACKUP_FILE
fi

# Step 5: Clean up old backups
echo -e "${YELLOW}Step 5/5: Cleaning up old backups...${NC}"
DELETED_COUNT=0

find $BACKUP_DIR -name "${DB_NAME}_*.sql.gz" -type f -mtime +$RETENTION_DAYS | while read old_backup; do
    rm -f "$old_backup"
    DELETED_COUNT=$((DELETED_COUNT + 1))
    echo -e "  ${YELLOW}Deleted:${NC} $(basename $old_backup)"
done

if [ $DELETED_COUNT -eq 0 ]; then
    echo -e "${GREEN}✓ No old backups to clean${NC}"
else
    echo -e "${GREEN}✓ Cleaned up $DELETED_COUNT old backup(s)${NC}"
fi

# Generate backup report
REPORT_FILE="logs/backup-${TIMESTAMP}.log"
mkdir -p logs

cat > $REPORT_FILE << EOF
═══════════════════════════════════════════════════════════════
Database Backup Report - 25rp20484_mutoniwase
═══════════════════════════════════════════════════════════════

Timestamp: $(date '+%Y-%m-%d %H:%M:%S')
Database: $DB_NAME
Namespace: $NAMESPACE
MySQL Pod: $MYSQL_POD

Backup Details:
- File: $COMPRESSED_FILE
- Size: $(du -h $COMPRESSED_FILE | cut -f1)
- Status: SUCCESS

Retention Policy: $RETENTION_DAYS days
Backups in directory: $(ls -1 $BACKUP_DIR/${DB_NAME}_*.sql.gz 2>/dev/null | wc -l)

═══════════════════════════════════════════════════════════════
EOF

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         Database Backup Completed Successfully! ✓         ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Backup file:${NC} $COMPRESSED_FILE"
echo -e "${BLUE}Report:${NC} $REPORT_FILE"
echo ""
echo -e "${YELLOW}To restore this backup, run:${NC}"
echo -e "  gunzip -c $COMPRESSED_FILE | kubectl exec -i -n $NAMESPACE $MYSQL_POD -- mysql -u $DB_USER -p$DB_PASS $DB_NAME"
echo ""