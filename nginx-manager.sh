#!/bin/bash

# Nginx Backup & Restore Script
# Author: Your Name
# Date: $(date)

BACKUP_DIR="/backup/nginx"
DATE=$(date +%F_%H-%M-%S)
BACKUP_NAME="nginx-backup-$DATE.tar.gz"

# Ensure backup directory exists
mkdir -p $BACKUP_DIR

# Function to take backup
backup_nginx() {
    TMP_DIR="/tmp/nginx-backup-$DATE"
    mkdir -p $TMP_DIR

    echo ">>> Backing up Nginx configuration..."
    sudo cp -r /etc/nginx $TMP_DIR/

    echo ">>> Backing up web files..."
    sudo cp -r /var/www $TMP_DIR/

    echo ">>> Backing up SSL certificates..."
    if [ -d "/etc/letsencrypt" ]; then
        sudo cp -r /etc/letsencrypt $TMP_DIR/
    fi

    echo ">>> Creating compressed archive..."
    sudo tar -czvf $BACKUP_DIR/$BACKUP_NAME -C /tmp $(basename $TMP_DIR)

    sudo rm -rf $TMP_DIR
    echo ">>> Backup complete! File: $BACKUP_DIR/$BACKUP_NAME"
}

# Function to restore backup
restore_nginx() {
    echo ">>> Available backups:"
    ls -1 $BACKUP_DIR/*.tar.gz 2>/dev/null

    echo -n "Enter the full path of the backup file to restore: "
    read BACKUP_FILE

    if [ ! -f "$BACKUP_FILE" ]; then
        echo ">>> ERROR: Backup file not found!"
        exit 1
    fi

    TMP_RESTORE="/tmp/nginx-restore"
    mkdir -p $TMP_RESTORE

    echo ">>> Extracting backup..."
    sudo tar -xzvf $BACKUP_FILE -C $TMP_RESTORE

    echo ">>> Restoring Nginx configuration..."
    sudo cp -r $TMP_RESTORE/*/nginx/* /etc/nginx/

    echo ">>> Restoring web files..."
    sudo cp -r $TMP_RESTORE/*/www/* /var/www/

    if [ -d "$TMP_RESTORE/*/letsencrypt" ]; then
        echo ">>> Restoring SSL certificates..."
        sudo cp -r $TMP_RESTORE/*/letsencrypt/* /etc/letsencrypt/
    fi

    echo ">>> Fixing permissions..."
    sudo chown -R www-data:www-data /var/www/
    sudo chmod -R 755 /var/www/

    echo ">>> Testing Nginx configuration..."
    sudo nginx -t

    echo ">>> Restarting Nginx..."
    sudo systemctl restart nginx

    sudo rm -rf $TMP_RESTORE
    echo ">>> Restore complete!"
}

# Menu
echo "=============================="
echo "  Nginx Backup & Restore Tool "
echo "=============================="
echo "1) Backup Nginx"
echo "2) Restore Nginx"
echo "3) Exit"
echo -n "Choose an option [1-3]: "
read choice

case $choice in
    1) backup_nginx ;;
    2) restore_nginx ;;
    3) echo "Exiting..."; exit 0 ;;
    *) echo "Invalid option!" ;;
esac
