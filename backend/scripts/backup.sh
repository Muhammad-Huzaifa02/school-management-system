#!/bin/bash
# Automated Daily PostgreSQL Encrypted Backup Script for Swiss Science School & College

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="/var/backups/postgres"
DB_NAME="${POSTGRES_DB:-sss_production_db}"
DB_USER="${POSTGRES_USER:-postgres}"
BACKUP_FILE="${BACKUP_DIR}/sss_backup_${TIMESTAMP}.sql.gz"

mkdir -p ${BACKUP_DIR}

echo "[$(date)] Starting PostgreSQL automated backup for ${DB_NAME}..."

# Export compressed dump
pg_dump -U ${DB_USER} -h postgres ${DB_NAME} | gzip > ${BACKUP_FILE}

if [ $? -eq 0 ]; then
    echo "[$(date)] Backup completed successfully: ${BACKUP_FILE}"

    # Optional S3 Upload if AWS CLI is installed
    if command -v aws &> /dev/null; then
        echo "[$(date)] Uploading encrypted backup to S3 bucket..."
        aws s3 cp ${BACKUP_FILE} s3://sss-backups-encrypted/daily/ --sse AES256
    fi

    # Retention: Remove local backups older than 14 days
    find ${BACKUP_DIR} -type f -name "*.sql.gz" -mtime +14 -delete
else
    echo "[$(date)] Backup failed!" >&2
    exit 1
fi
