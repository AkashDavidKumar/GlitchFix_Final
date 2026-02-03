#!/bin/bash
# Database Export Script for Debug Marathon (Linux/Mac)

DB_NAME="debug_marathon_v3"
BACKUP_FILE="database_backup.sql"

echo "Exporting Debug Marathon Database..."
echo

# Try to export the database
if command -v mysqldump &> /dev/null; then
    echo "[INFO] Attempting to export database: $DB_NAME"
    
    # Try without password first
    mysqldump -h localhost -u root $DB_NAME > $BACKUP_FILE 2>/dev/null
    
    if [[ $? -eq 0 && -f $BACKUP_FILE ]]; then
        FILE_SIZE=$(stat -f%z "$BACKUP_FILE" 2>/dev/null || stat -c%s "$BACKUP_FILE" 2>/dev/null)
        if [[ $FILE_SIZE -gt 100 ]]; then
            echo "[SUCCESS] Database exported successfully: $BACKUP_FILE ($FILE_SIZE bytes)"
            exit 0
        fi
    fi
    
    # Try with password prompt
    echo "[INFO] Attempting export with password prompt..."
    mysqldump -h localhost -u root -p $DB_NAME > $BACKUP_FILE
    
    if [[ $? -eq 0 && -f $BACKUP_FILE ]]; then
        FILE_SIZE=$(stat -f%z "$BACKUP_FILE" 2>/dev/null || stat -c%s "$BACKUP_FILE" 2>/dev/null)
        echo "[SUCCESS] Database exported successfully: $BACKUP_FILE ($FILE_SIZE bytes)"
        exit 0
    fi
fi

echo "[ERROR] Could not export database automatically."
echo
echo "Manual export options:"
echo "1. Use phpMyAdmin:"
echo "   - Go to http://localhost/phpmyadmin"
echo "   - Select database: $DB_NAME"
echo "   - Click Export > Go"
echo "   - Save as: $BACKUP_FILE"
echo
echo "2. Use MySQL command line:"
echo "   mysqldump -h localhost -u root -p $DB_NAME > $BACKUP_FILE"
echo
exit 1